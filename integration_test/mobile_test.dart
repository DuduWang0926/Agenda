import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/day_test.dart' as dates;
import '../test/repeat_test.dart' as repeats;
import '../test/calendar_test.dart' as calendar;
import '../test/advanced_test.dart' as advanced;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Run the exact same fixtures against device SQLite and private temp files.
  group('Android T01–T04', dates.main);
  group('Android T05', repeats.main);
  group('Android T06', calendar.main);
  group('Android P09', advanced.main);
}
