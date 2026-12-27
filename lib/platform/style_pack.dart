import 'dart:convert';
import 'dart:io';

typedef StyleColors = (String, int, int);

class StylePack {
  StylePack._(this.directory);
  final Directory directory;
  final lights = <String, StyleColors>{};
  final gradients = <String, StyleColors>{};
  final photos = <String, String>{};
  static const count = 24;
  static Directory get location => Directory(
    '${File(Platform.resolvedExecutable).parent.path}/dlc/MSToDoStyle',
  );
  File photo(String id, {bool thumb = false}) =>
      File('${directory.path}/$id${thumb ? '_thumb' : ''}.jpg');

  static StylePack? load(Directory directory) {
    try {
      final result = StylePack._(directory);
      final file = File('${directory.path}/themes.json');
      if (file.lengthSync() > 32768) return null;
      final data = jsonDecode(file.readAsStringSync());
      if (data is! Map<String, dynamic> || data.length != count) return null;
      for (final entry in data.entries) {
        final id = entry.key;
        if (!RegExp(r'^[a-z_]{1,32}$').hasMatch(id) ||
            id == 'agenda' ||
            id == 'blue') {
          return null;
        }
        switch (entry.value) {
          case [String name, 'photo']:
            if (result.photo(id).lengthSync() == 0 ||
                result.photo(id, thumb: true).lengthSync() == 0) {
              return null;
            }
            result.photos[id] = name;
          case [String name, String kind, int a, int b]
              when kind == 'light' || kind == 'gradient':
            if (a < 0xff000000 ||
                a > 0xffffffff ||
                b < 0xff000000 ||
                b > 0xffffffff) {
              return null;
            }
            final palette = kind == 'light' ? result.lights : result.gradients;
            palette[id] = (name, a, b);
          default:
            return null;
        }
      }
      if (result.photos.length != 9 ||
          result.gradients.length != 7 ||
          File('${directory.path}/completed.wav').lengthSync() < 44) {
        return null;
      }
      return result;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }
}
