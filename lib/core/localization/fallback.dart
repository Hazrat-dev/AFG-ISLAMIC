import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Uses Dari (fa) for Flutter's own texts where Pashto is not provided.
class PashtoFallback<T> extends LocalizationsDelegate<T> {
  const PashtoFallback(this.inner);
  final LocalizationsDelegate<T> inner;
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ps';
  @override
  Future<T> load(Locale locale) => inner.load(const Locale('fa'));
  @override
  bool shouldReload(PashtoFallback<T> old) => false;
}

const appDelegates = <LocalizationsDelegate<dynamic>>[
  ...GlobalMaterialLocalizations.delegates,
  PashtoFallback<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  PashtoFallback<CupertinoLocalizations>(GlobalCupertinoLocalizations.delegate),
  PashtoFallback<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
];
