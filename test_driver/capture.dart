import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  timeout: const Duration(minutes: 10),
  responseDataCallback: (data) async {
    final screenshots = (data?['screenshots'] as Map?)?.cast<String, String>();
    if (screenshots == null || screenshots.length != 102) {
      throw StateError(
        'Expected 102 screenshots in the Android test response.',
      );
    }
    final output = Directory('docs/screenshots');
    for (final entry in screenshots.entries) {
      if (!RegExp(r'^(main|light)/[a-z0-9-]+$').hasMatch(entry.key)) {
        throw StateError('Invalid screenshot name: ${entry.key}');
      }
      final file = File('${output.path}/${entry.key}.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(base64Decode(entry.value));
    }
    stdout.writeln(
      'Captured ${screenshots.length} screenshots in ${output.path}.',
    );
  },
);
