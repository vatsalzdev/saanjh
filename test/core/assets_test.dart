import 'dart:convert';
import 'dart:io';

import 'package:dementia_care/core/l10n/object_names.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_object.dart';
import 'package:dementia_care/features/games/domain/object_catalog.dart';
import 'package:dementia_care/features/games/domain/object_category.dart';
import 'package:dementia_care/l10n/generated/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('object catalog', () {
    test('has at least 40 objects across at least 8 categories', () {
      expect(objectCatalog.length, greaterThanOrEqualTo(40));
      final Set<ObjectCategory> categories = objectCatalog
          .map((GameObject object) => object.categoryId)
          .toSet();
      expect(categories.length, greaterThanOrEqualTo(8));
    });

    test('IDs and name keys are unique', () {
      final Set<String> ids = objectCatalog
          .map((GameObject object) => object.id)
          .toSet();
      final Set<String> keys = objectCatalog
          .map((GameObject object) => object.nameKey)
          .toSet();
      expect(ids.length, objectCatalog.length);
      expect(keys.length, objectCatalog.length);
    });

    test('every bundled image exists', () {
      for (final GameObject object in objectCatalog) {
        final File file = File(object.assetPath);
        expect(file.existsSync(), isTrue, reason: object.assetPath);
      }
    });

    test('every name key resolves to non-empty English text', () {
      final AppLocalizationsEn l10n = AppLocalizationsEn();
      for (final GameObject object in objectCatalog) {
        final String name = localizedObjectName(l10n, object.nameKey);
        expect(name.trim(), isNotEmpty, reason: object.nameKey);
        expect(name, isNot(object.nameKey));
      }
    });

    test('easy tier dominates the shared dataset', () {
      final int easy = objectCatalog
          .where((GameObject object) => object.tier == Difficulty.easy)
          .length;
      expect(easy / objectCatalog.length, greaterThan(0.5));
    });
  });

  group('asset folders', () {
    test('demo family portraits exist', () {
      final Directory dir = Directory('assets/images/family');
      final List<FileSystemEntity> files = dir.listSync();
      expect(files.whereType<File>().length, greaterThanOrEqualTo(4));
    });

    test('Daybreak font files are bundled', () {
      for (final String file in <String>[
        'assets/fonts/Baloo2-SemiBold.ttf',
        'assets/fonts/Baloo2-Bold.ttf',
        'assets/fonts/Lexend-Regular.ttf',
        'assets/fonts/Lexend-Medium.ttf',
        'assets/fonts/Lexend-SemiBold.ttf',
      ]) {
        expect(File(file).existsSync(), isTrue, reason: file);
      }
    });

    test('font licence texts are bundled', () {
      expect(File('assets/fonts/OFL-Baloo2.txt').existsSync(), isTrue);
      expect(File('assets/fonts/OFL-Lexend.txt').existsSync(), isTrue);
      expect(File('assets/licenses/OpenMoji-LICENSE.txt').existsSync(), isTrue);
    });

    test('every asset referenced in pubspec is on disk', () {
      final String pubspec = File('pubspec.yaml').readAsStringSync();
      final RegExp assetDir = RegExp(
        r'^\s+- (assets/[^\s]+)$',
        multiLine: true,
      );
      for (final RegExpMatch match in assetDir.allMatches(pubspec)) {
        final String path = match.group(1)!;
        expect(
          FileSystemEntity.isDirectorySync(path) || File(path).existsSync(),
          isTrue,
          reason: path,
        );
      }
    });
  });

  group('ARB', () {
    late Map<String, dynamic> arb;

    setUpAll(() {
      arb = jsonDecode(
        File('lib/l10n/app_en.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
    });

    test('every placeholder is documented', () {
      for (final MapEntry<String, dynamic> entry in arb.entries) {
        if (entry.key.startsWith('@') || entry.key == '@@locale') {
          continue;
        }
        final String text = entry.value as String;
        final Iterable<RegExpMatch> placeholders = RegExp(r'\{(\w+)\}')
            .allMatches(text);
        for (final RegExpMatch placeholder in placeholders) {
          final Map<String, dynamic>? meta =
              arb['@${entry.key}'] as Map<String, dynamic>?;
          final Map<String, dynamic>? specs =
              meta?['placeholders'] as Map<String, dynamic>?;
          expect(
            specs?.containsKey(placeholder.group(1)),
            isTrue,
            reason: '${entry.key} documents {${placeholder.group(1)}}',
          );
        }
      }
    });

    test('no key ends up as visible English inside a widget file', () {
      // A small guard against strings that bypass localization. We only flag
      // quoted text inside Text(...) that contains letters and a space.
      final RegExp literalText = RegExp(r"Text\(\s*'([^']*[A-Za-z][^']*)'");
      final List<File> files = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (File file) =>
                file.path.endsWith('.dart') &&
                !file.path.contains('/l10n/generated/'),
          )
          .toList();
      final List<String> offenders = <String>[];
      for (final File file in files) {
        for (final RegExpMatch match in literalText.allMatches(
          file.readAsStringSync(),
        )) {
          offenders.add('${file.path}: ${match.group(1)}');
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));
    });
  });
}
