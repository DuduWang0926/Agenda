import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:basic_utils/basic_utils.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../storage/local_inbox.dart';

typedef _Map = Map<String, dynamic>;
const _port = 46728;
const _limit = 32 * 1024 * 1024;
final _random = Random.secure();

String _randomToken() =>
    base64UrlEncode(List.generate(32, (_) => _random.nextInt(256)));
String _pin(List<int> der) =>
    base64UrlEncode(sha256.convert(der).bytes.take(16).toList())
        .replaceAll('=', '');

_Map _identity() {
  final pair = CryptoUtils.generateEcKeyPair();
  final key = pair.privateKey as ECPrivateKey;
  final csr = X509Utils.generateEccCsrPem(
    {'CN': 'Agenda'},
    key,
    pair.publicKey as ECPublicKey,
  );
  final cert = X509Utils.generateSelfSignedCertificate(key, csr, 3650);
  return {
    'cert': cert,
    'key': CryptoUtils.encodeEcPrivateKeyToPem(key),
    'pin': _pin(CryptoUtils.getBytesFromPEMString(cert)),
  };
}

bool _local(String value) {
  final ip = InternetAddress.tryParse(value);
  if (ip == null || ip.type != InternetAddressType.IPv4) return false;
  final b = ip.rawAddress;
  return ip.isLoopback ||
      b[0] == 10 ||
      b[0] == 192 && b[1] == 168 ||
      b[0] == 172 && b[1] >= 16 && b[1] <= 31 ||
      b[0] == 169 && b[1] == 254;
}

Future<List<String>> lanAddresses() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  );
  final ips = [
    for (final i in interfaces)
      for (final a in i.addresses)
        if (_local(a.address)) a.address,
  ];
  ips.sort(
    (a, b) =>
        (b.startsWith('192.168.') ? 1 : 0) - (a.startsWith('192.168.') ? 1 : 0),
  );
  return ips;
}

Future<_Map> _read(SecureSocket socket) async {
  final data = BytesBuilder(copy: false);
  await for (final chunk in socket) {
    if (data.length + chunk.length > _limit) {
      throw const FormatException('同步数据超过 32 MB');
    }
    data.add(chunk);
    if (chunk.last == 10) {
      return jsonDecode(utf8.decode(data.takeBytes())) as _Map;
    }
  }
  throw const SocketException('连接已断开');
}

Future<void> _write(SecureSocket socket, _Map value) async {
  final bytes = utf8.encode('${jsonEncode(value)}\n');
  if (bytes.length > _limit) throw const FormatException('同步数据超过 32 MB');
  socket.add(bytes);
  await socket.flush().timeout(const Duration(seconds: 15));
}

String _describe(Object e) {
  if (e is SyncConflicts) return '有修改冲突，请选择保留的版本';
  if (e is HandshakeException) return '电脑证书不匹配，请核对地址并重新配对';
  if (e is TimeoutException) return '连接超时，请检查电脑防火墙和 Wi-Fi 设备隔离';
  if (e is SocketException) {
    if ([13, 10013, 1].contains(e.osError?.errorCode)) return '网络权限不足，请允许局域网访问';
    return '连接失败，请检查对端是否在线、同一 Wi-Fi、网络隔离和防火墙';
  }
  if (e is StateError) return e.message;
  if (e is FormatException) return e.message;
  return '同步未完成，请检查连接并重试';
}

/// One Windows listener and one Android initiator. UDP carries hints only.
/// No pairing secret or task content is sent before checking the TLS pin.
class LanSync extends ChangeNotifier {
  LanSync(
    this.store, {
    required this.host,
    this.port = _port,
    this.automatic = true,
    this.discoveryInterface,
    this.discoveryTarget,
  });
  final InternetAddress? discoveryInterface, discoveryTarget;
  final LocalInbox store;
  final bool host, automatic;
  final int port;
  _Map _config = {};
  SecureServerSocket? _server;
  RawDatagramSocket? _udp;
  final _connections = <SecureSocket>{};
  Timer? _timer;
  bool _closed = false, busy = false;
  int _generation = 0;
  String? error, code, discoveryError;
  String status = '未配对';
  String? get peer => _config['peer'];
  String? get pin => _config['pin'];
  String? get address => _config['address'];
  bool get listening => _server != null;
  DateTime? last;
  int pending = 0;
  List<String> addresses = [];
  String? selected;
  String get invite => 'agenda1 ${selected ?? ''} $pin';
  DateTime? _until;
  Timer? _expiry;
  bool get inviting => _until?.isAfter(DateTime.now()) ?? false;
  Completer<bool>? _approval;
  bool get approving => _approval != null;
  List<SyncConflict> conflicts = [];
  final choices = <String, bool>{};
  void _notify() {
    if (!_closed) notifyListeners();
  }

  Future<void> load() async {
    final data = await store.db
        .customSelect('SELECT config FROM lan_identity WHERE id=1')
        .getSingleOrNull();
    if (_closed || data == null) return;
    _config = jsonDecode(data.read<String>('config'));
    if (peer != null) await start();
  }

  Future<void> _save({bool reset = false}) async {
    await store.db.transaction(() async {
      if (reset) await store.db.customStatement('DELETE FROM sync_peers');
      await store.db.customStatement(
        'INSERT OR REPLACE INTO lan_identity VALUES(1,?)',
        [jsonEncode(_config)],
      );
    });
  }

  Future<void> start() async {
    if (_closed || busy) return;
    busy = true;
    error = null;
    _notify();
    final epoch = _generation;
    try {
      if (host) {
        addresses = await lanAddresses();
        if (!addresses.contains(selected)) selected = addresses.firstOrNull;
        if (pin == null) {
          _config = await compute((_) => _identity(), null);
          if (_closed || epoch != _generation) return;
          await _save();
        }
        if (_server == null) {
          final ctx = SecurityContext()
            ..useCertificateChainBytes(utf8.encode(_config['cert']))
            ..usePrivateKeyBytes(utf8.encode(_config['key']));
          final server = await SecureServerSocket.bind(
            InternetAddress.anyIPv4,
            port,
            ctx,
          );
          if (_closed || epoch != _generation) {
            await server.close();
            return;
          }
          _server = server;
          server.listen(
            _serve,
            onError: (Object e) {
              error = _describe(e);
              _notify();
            },
          );
        }
      }
      if (automatic) await _discovery();
      if (_closed || epoch != _generation) return;
      if (peer != null) {
        await refresh();
        status = host ? '等待手机连接' : '已配对';
        if (automatic) {
          _timer ??= Timer.periodic(const Duration(seconds: 20), (_) {
            if (host) {
              unawaited(refresh());
              if (last == null ||
                  DateTime.now().difference(last!).inSeconds > 65) {
                status = '手机离线或网络隔离，请检查连接';
              }
            } else if (conflicts.isEmpty) {
              unawaited(sync());
            }
          });
        }
      }
    } catch (e) {
      error = _describe(e);
    } finally {
      busy = false;
      _notify();
    }
    if (!host && automatic && peer != null && !_closed) unawaited(sync());
  }

  Future<void> refresh() async {
    final id = peer;
    if (_closed || id == null) return;
    try {
      final count = await store.pendingCount(id);
      final stamp = await store.lastSync(id);
      if (id == peer) {
        pending = count;
        last = stamp;
        _notify();
      }
    } catch (e) {
      if (!_closed) {
        error = _describe(e);
        _notify();
      }
    }
  }

  Future<void> openInvite() async {
    if (peer != null) return;
    await start();
    if (listening && peer == null) {
      _until = DateTime.now().add(const Duration(minutes: 2));
      _expiry?.cancel();
      _expiry = Timer(const Duration(minutes: 2), () {
        if (peer != null || _closed) return;
        _stop();
        code = null;
        status = '配对码已过期，请重新配对';
        _notify();
      });
      status = '请在两分钟内扫码';
      _notify();
    }
  }

  void approve(bool allow) {
    final pending = _approval;
    if (pending != null && !pending.isCompleted) pending.complete(allow);
  }

  Future<void> _serve(SecureSocket socket) async {
    if (_closed ||
        _connections.length >= 6 ||
        !_local(socket.remoteAddress.address)) {
      socket.destroy();
      return;
    }
    _connections.add(socket);
    final epoch = _generation;
    try {
      final msg = await _read(socket).timeout(const Duration(seconds: 15));
      if (epoch != _generation || _closed) return;
      final id = msg['id'] as String;
      if (id.isEmpty || id.length > 128 || id == store.deviceId) return;
      if (msg['op'] == 'pair') {
        if (peer != null ||
            !inviting ||
            approving ||
            !RegExp(r'^\d{6}$').hasMatch(msg['code'] as String)) {
          await _write(socket, {'error': '请在电脑上重新开启配对'});
          return;
        }
        final approval = _approval = Completer<bool>();
        code = msg['code'];
        _notify();
        final ok = await approval.future.timeout(
          const Duration(seconds: 60),
          onTimeout: () => false,
        );
        if (epoch != _generation || _closed) return;
        _approval = null;
        code = null;
        _notify();
        if (!ok || !inviting) {
          await _write(socket, {'error': '配对已拒绝或过期'});
          return;
        }
        _until = null;
        _expiry?.cancel();
        _config.addAll({
          'peer': id,
          'token': _randomToken(),
          'address': socket.remoteAddress.address,
        });
        await _save(reset: true);
        await start();
        if (epoch == _generation) {
          await _write(socket, {
            'id': store.deviceId,
            'token': _config['token'],
          });
        }
        return;
      }
      if (peer != id ||
          _config['token'] == null ||
          msg['token'] != _config['token']) {
        await _write(socket, {'error': '设备未获授权，请取消配对后重新连接'});
        return;
      }
      if (msg['op'] == 'unlink') {
        await _write(socket, {'ok': true});
        await unlink(remote: false);
        return;
      }
      if (msg['op'] != 'sync' || busy) return;
      busy = true;
      status = '正在同步';
      _notify();
      try {
        final result = await store.acceptSync(
          id,
          msg['packet'],
          takeRemote: choices,
        );
        if (epoch != _generation || _closed) return;
        if (address != socket.remoteAddress.address) {
          _config['address'] = socket.remoteAddress.address;
          await _save();
        }
        await _write(socket, {'packet': result});
        _success();
      } on SyncConflicts catch (e) {
        conflicts = e.items;
        error = _describe(e);
        await _write(socket, {'error': '请在电脑的同步设置中处理冲突'});
      } catch (e) {
        error = _describe(e);
        await _write(socket, {'error': '同步失败，请检查电脑上的同步设置'});
      } finally {
        busy = false;
        if (epoch == _generation) {
          await refresh();
          _notify();
        }
      }
    } catch (_) {
      // Invalid, interrupted or expired connections get no application data.
    } finally {
      _connections.remove(socket);
      await socket.close().catchError((_) {});
      socket.destroy();
    }
  }

  void _success() {
    conflicts = [];
    choices.clear();
    status = '同步完成';
    error = null;
  }

  Future<_Map> _call(String ip, String fingerprint, _Map msg) async {
    if (!_local(ip) || !RegExp(r'^[A-Za-z0-9_-]{22}$').hasMatch(fingerprint)) {
      throw const FormatException('请检查局域网 IPv4 地址和 22 位配对指纹');
    }
    final epoch = _generation;
    final socket = await SecureSocket.connect(
      ip,
      port,
      context: SecurityContext(),
      onBadCertificate: (cert) => _pin(cert.der) == fingerprint,
      timeout: const Duration(seconds: 5),
    );
    _connections.add(socket);
    try {
      if (_closed || epoch != _generation) throw StateError('连接已取消');
      if (socket.peerCertificate == null ||
          _pin(socket.peerCertificate!.der) != fingerprint) {
        throw const HandshakeException('证书不匹配');
      }
      await _write(socket, {'id': store.deviceId, ...msg});
      final data = await _read(socket)
          .timeout(Duration(seconds: msg['op'] == 'pair' ? 70 : 30));
      if (_closed || epoch != _generation) throw StateError('连接已取消');
      if (data['error'] != null) throw StateError(data['error']);
      return data;
    } finally {
      _connections.remove(socket);
      socket.destroy();
    }
  }

  Future<void> pair(String invitation) async {
    if (host || busy || peer != null || _closed) return;
    busy = true;
    error = null;
    try {
      final parts = invitation.trim().split(RegExp(r'\s+'));
      if (parts.length != 3 || parts.first != 'agenda1') {
        throw const FormatException('无效的 Agenda 配对信息');
      }
      code = _random.nextInt(1000000).toString().padLeft(6, '0');
      status = '请在电脑上核对确认码';
      _notify();
      final reply = await _call(parts[1], parts[2], {
        'op': 'pair',
        'code': code,
      });
      _config = {
        'peer': reply['id'] as String,
        'token': reply['token'] as String,
        'address': parts[1],
        'pin': parts[2],
      };
      await _save(reset: true);
    } catch (e) {
      error = _describe(e);
      status = '未配对';
    } finally {
      busy = false;
      code = null;
      _notify();
    }
    if (peer != null) await start();
  }

  Future<void> sync({String? ip}) async {
    final id = peer;
    if (busy || id == null || _closed) return;
    if (host) {
      if (!listening) await start();
      if (!listening) return;
      error = null;
      status = '已请求同步，等待手机响应';
      _send('wake', InternetAddress(address!));
      _notify();
      return;
    }
    final epoch = _generation;
    busy = true;
    status = '正在同步';
    error = null;
    _notify();
    try {
      final target = ip ?? address!;
      final request = await store.beginSync(id);
      if (epoch != _generation || _closed) return;
      final reply = await _call(target, pin!, {
        'op': 'sync',
        'token': _config['token'],
        'packet': request,
      });
      await store.finishSync(id, reply['packet'], takeRemote: choices);
      if (epoch != _generation || _closed) return;
      if (target != address) {
        _config['address'] = target;
        await _save();
      }
      _success();
    } on SyncConflicts catch (e) {
      conflicts = e.items;
      error = _describe(e);
    } catch (e) {
      error = _describe(e);
      status = '等待重试';
    } finally {
      busy = false;
      if (epoch == _generation) {
        await refresh();
        if (error != null && conflicts.isEmpty) _probe();
        _notify();
      }
    }
  }

  // UDP messages contain a short public certificate hint. The source IP
  // is only persisted after a successful pinned TLS exchange.
  DateTime _nextHint = DateTime(2000);
  void _send(String op, InternetAddress target) {
    if (pin == null || peer == null) return;
    try {
      _udp?.send(
        utf8.encode('Agenda1 $op ${pin!.substring(0, 10)}'),
        target,
        port,
      );
    } on SocketException {
      discoveryError = '自动发现受限，可手动连接';
    }
  }

  void _probe() {
    if (host || !automatic) return;
    _send('find', discoveryTarget ?? InternetAddress('255.255.255.255'));
  }

  Future<void> _discovery() async {
    if (_udp != null || peer == null) return;
    try {
      final socket = await RawDatagramSocket.bind(
        discoveryInterface ?? InternetAddress.anyIPv4,
        port,
      );
      if (_closed || peer == null) {
        socket.close();
        return;
      }
      _udp = socket..broadcastEnabled = true;
      discoveryError = null;
      socket.listen(
        (event) {
          if (event != RawSocketEvent.read) return;
          final d = socket.receive();
          if (d == null ||
              peer == null ||
              d.data.length > 64 ||
              !_local(d.address.address)) {
            return;
          }
          final msg = ascii.decode(d.data, allowInvalid: true);
          final tag = pin!.substring(0, 10);
          if (host && msg == 'Agenda1 find $tag') {
            _send('here', d.address);
          } else if (!host &&
              !busy &&
              conflicts.isEmpty &&
              ((msg == 'Agenda1 here $tag' && d.address.address != address) ||
                  msg == 'Agenda1 wake $tag') &&
              DateTime.now().isAfter(_nextHint)) {
            _nextHint = DateTime.now().add(const Duration(seconds: 6));
            unawaited(sync(ip: d.address.address));
          }
        },
        onError: (Object e) {
          discoveryError = '自动发现受限，可手动连接';
          _notify();
        },
      );
      _probe();
    } on SocketException {
      discoveryError = '自动发现受限，可手动连接';
    }
  }

  Future<void> unlink({bool remote = true}) async {
    if (!host && peer != null && remote && !busy) {
      busy = true;
      _notify();
      try {
        await _call(address!, pin!, {
          'op': 'unlink',
          'token': _config['token'],
        }).timeout(const Duration(seconds: 6));
      } catch (_) {
        /* Local revocation must also work offline. */
      }
    }
    _stop();
    _config = {};
    last = null;
    pending = 0;
    conflicts = [];
    choices.clear();
    code = null;
    status = '未配对';
    error = null;
    busy = false;
    discoveryError = null;
    await store.db.transaction(() async {
      await store.db.customStatement('DELETE FROM lan_identity');
      await store.db.customStatement('DELETE FROM sync_peers');
    });
    _notify();
  }

  void _stop() {
    _generation++;
    _expiry?.cancel();
    _timer?.cancel();
    _timer = null;
    approve(false);
    _approval = null;
    _until = null;
    _udp?.close();
    _udp = null;
    unawaited(_server?.close());
    _server = null;
    for (final s in _connections.toList()) {
      s.destroy();
    }
  }

  @override
  void dispose() {
    _closed = true;
    _stop();
    super.dispose();
  }
}
