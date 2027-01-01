import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:islamic/core/localization/strings.dart';
import 'package:islamic/core/services/settings.dart';
import 'package:islamic/main.dart';

void main() {
  test('all languages have the same keys', () {
    for (final m in strings.values) {
      expect(m.keys.toSet(), strings['en']!.keys.toSet());
    }
  });

  for (final code in ['fa', 'ps', 'ar', 'en']) {
    testWidgets('home layout direction: $code', (tester) async {
      SharedPreferences.setMockInitialValues({'language': code});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(ProviderScope(
          overrides: [prefsProvider.overrideWithValue(prefs)],
          child: const IslamicApp()));
      await tester.pumpAndSettle();
      expect(Directionality.of(tester.element(find.byType(NavigationBar))),
          code == 'en' ? TextDirection.ltr : TextDirection.rtl);
      expect(tester.takeException(), isNull);
    });
  }
}
