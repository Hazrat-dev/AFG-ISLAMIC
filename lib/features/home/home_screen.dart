import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date =
        MaterialLocalizations.of(context).formatFullDate(DateTime.now());
    return ListView(padding: const EdgeInsets.all(20), children: [
      Row(children: [
        const Logo(),
        const SizedBox(width: 12),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text('AFG ISLAMIC', style: text.titleLarge),
              Text(context.tr('tagline')),
            ])),
      ]),
      const SizedBox(height: 16),
      Text(date),
      Text('${context.tr('location')}: ${context.tr('notSet')}'),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: emerald,
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(80), bottom: Radius.circular(12)),
          border: Border.all(color: gold),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: Column(children: [
            Text(context.tr('nextPrayer'),
                style: text.headlineSmall?.copyWith(color: gold)),
            Text(context.tr('prayerLater'), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Wrap(spacing: 16, runSpacing: 8, children: [
              for (final p in ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'])
                Text('${context.tr(p)}\n--:--', textAlign: TextAlign.center),
            ]),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      Row(children: [
        for (final r in ['quran', 'qibla'])
          Expanded(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilledButton(
                onPressed: () => context.go('/$r'), child: Text(context.tr(r))),
          )),
      ]),
      const SizedBox(height: 16),
      ListTile(
          title: Text(context.tr('dailyVerse')),
          subtitle: Text(context.tr('verseLater'))),
      const Divider(),
      ListTile(
        title: Text(context.tr('dailyDhikr')),
        subtitle: Text('سُبْحَانَ ٱللَّٰهِ',
            textDirection: TextDirection.rtl, style: text.headlineMedium),
      ),
    ]);
  }
}
