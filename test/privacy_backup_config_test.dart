import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android backup excludes local app data', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest.contains('android:allowBackup="false"'), isTrue);
    expect(manifest.contains('@xml/backup_rules'), isTrue);
    expect(manifest.contains('@xml/data_extraction_rules'), isTrue);

    final backup = File('android/app/src/main/res/xml/backup_rules.xml').readAsStringSync();
    expect(backup.contains('<exclude domain="database"'), isTrue);
    expect(backup.contains('<exclude domain="sharedpref"'), isTrue);
    expect(backup.contains('<exclude domain="file"'), isTrue);

    final extraction = File('android/app/src/main/res/xml/data_extraction_rules.xml').readAsStringSync();
    expect(extraction.contains('<cloud-backup>'), isTrue);
    expect(extraction.contains('<device-transfer>'), isTrue);
  });
}
