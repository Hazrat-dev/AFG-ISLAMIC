import 'package:flutter/cupertino.dart';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/localization/strings.dart';
import 'core/router.dart';
import 'core/services/settings.dart';
import 'core/theme/app_theme.dart';

// Pashto uses Persian Flutter UI translations as fallback.
// The app's own Pashto translations remain unchanged.
class PashtoFallbackDelegate<T> extends LocalizationsDelegate<T> {
  const PashtoFallbackDelegate(this.delegate);

  final LocalizationsDelegate<T> delegate;

  @override
  bool isSupported(Locale locale) {
    return locale.languageCode == 'ps' ||
        delegate.isSupported(locale);
  }

  @override
  Future<T> load(Locale locale) {
    final resolvedLocale = locale.languageCode == 'ps'
        ? const Locale('fa')
        : locale;

    return delegate.load(resolvedLocale);
  }

  @override
  bool shouldReload(covariant PashtoFallbackDelegate<T> old) {
    return delegate != old.delegate;
  }
}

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
        for (final code in strings.keys) Locale(code),
      ],

      localizationsDelegates: [
        PashtoFallbackDelegate<MaterialLocalizations>(
          GlobalMaterialLocalizations.delegate,
        ),
        PashtoFallbackDelegate<WidgetsLocalizations>(
          GlobalWidgetsLocalizations.delegate,
        ),
        PashtoFallbackDelegate<CupertinoLocalizations>(
          GlobalCupertinoLocalizations.delegate,
        ),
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
}

