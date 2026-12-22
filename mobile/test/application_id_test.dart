import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android application ID is unchanged', () {
    var file = File('android/app/build.gradle.kts');
    if (!file.existsSync()) file = File('android/app/build.gradle');
    final gradle = file.readAsStringSync();
    expect(gradle, matches(RegExp('applicationId\\s*=?\\s*["\']com\\.parsagram\\.messenger["\']')));
  });
}
