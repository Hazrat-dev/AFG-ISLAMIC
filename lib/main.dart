localizationsDelegates: GlobalMaterialLoimport 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/localization/strings.dart';
import 'core/router.dart';
import 'core/services/settings.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
      ],
      child: const IslamicApp(),
    ),
  );
}

class IslamicApp extends ConsumerWidget {
  const IslamicApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    final isRtl = ['fa', 'ps', 'ar'].contains(settings.language);

    return MaterialApp.router(
      title: 'AFG ISLAMIC',
      debugShowCheckedModeBanner: false,

      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: settings.themeMode,

      locale: Locale(settings.language),

      supportedLocales: [
        for (final code in strings.keys)
          Locale(code),
      ],

      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      builder: (context, child) {
        return Directionality(
          textDirection:
              isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },

      routerConfig: ref.watch(routerProvider),
    );
  }
}calizations.delegates,
builder: (context, child) {
  final rtl = ['fa', 'ps', 'ar'].contains(s.language);
  return Directionality(
    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
    child: child ?? const SizedBox.shrink(),
  );
},
routerConfig: ref.watch(routerProvider),import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/localization/strings.dart';
import 'core/router.dart';
import 'core/services/settings.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const IslamicApp(),
  ));
}

class IslamicApp extends ConsumerWidget {
  const IslamicApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return MaterialApp.router(
      title: 'AFG ISLAMIC',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: s.themeMode,
      locale: Locale(s.language),
      supportedLocales: [for (final c in strings.keys) Locale(c)],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
