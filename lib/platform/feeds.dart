import 'dart:convert';
import 'dart:io';

import '../domain/tasks.dart';
import '../domain/ics.dart';

Future<String> fetchCalendar(String address) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final response = await (await client.getUrl(Uri.parse(address)))
        .close()
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}');
    }
    var bytes = 0;
    return await response
        .timeout(const Duration(seconds: 20))
        .map((chunk) {
          bytes += chunk.length;
          if (bytes > 10000000) throw const FormatException('订阅超过 10 MB');
          return chunk;
        })
        .transform(utf8.decoder)
        .join();
  } finally {
    client.close(force: true);
  }
}

Future<void> refreshFeed(
  TaskStore store,
  Series feed,
  String zone, {
  Future<String> Function(String) fetch = fetchCalendar,
}) async {
  final preview = IcsPreview(await fetch(feed.source), zone: zone);
  if (preview.errors.isNotEmpty || preview.items.isEmpty) {
    throw const FormatException('订阅为空或解析失败，已保留缓存');
  }
  await store.importSeries(
    preview.items,
    feed.source,
    feed.seeds['calendar'],
    update: true,
    feedId: feed.id,
  );
}
