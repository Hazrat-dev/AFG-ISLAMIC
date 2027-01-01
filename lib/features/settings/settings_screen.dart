import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/localization/strings.dart';
import '../../core/services/settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  static const names = {'fa': 'دری', 'ps': 'پښتو', 'ar': 'العربية', 'en': 'English'};
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text(context.tr('language')),
      Wrap(spacing: 8, children: [
        for (final e in names.entries)
          ChoiceChip(
              label: Text(e.value),
              selected: s.language == e.key,
              onSelected: (_) => n.setLanguage(e.key)),
      ]),
      const SizedBox(height: 16),
      ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(context.tr('about')),
          onTap: () => context.push('/about')),
      const SizedBox(height: 16),
      Text(context.tr('theme')),
      Wrap(spacing: 8, children: [
        for (final m in ThemeMode.values)
          ChoiceChip(
              label: Text(context.tr(m.name)),
              selected: s.themeMode == m,
              onSelected: (_) => n.setTheme(m)),
      ]),
    ]);
  }
}
