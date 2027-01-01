import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import 'prayer.dart';

class PrayerCard extends ConsumerStatefulWidget {
  const PrayerCard({super.key});
  @override
  ConsumerState<PrayerCard> createState() => _PrayerCardState();
}

class _PrayerCardState extends ConsumerState<PrayerCard> {
  late final Timer timer;
  DateTime? picked;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(
        const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  String _clock(DateTime t) {
    final r = t.add(const Duration(seconds: 30));
    return '${r.hour.toString().padLeft(2, '0')}:'
        '${r.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final place = ref.watch(placeProvider);
    final en = Localizations.localeOf(context).languageCode == 'en';
    final now = DateTime.now().toUtc().add(offsetFor(place, DateTime.now()));
    final date = picked ?? DateTime(now.year, now.month, now.day);
    final times = prayerTimes(place, date);
    String? next;
    if (picked == null) {
      next = times.keys
          .where((k) => k != 'sunrise' && times[k]!.isAfter(now))
          .firstOrNull;
    }
    return Column(children: [
      DropdownButton<int>(
        isExpanded: true,
        value: place.city,
        items: [
          if (place.city < 0)
            DropdownMenuItem(value: -1, child: Text(context.tr('gps'))),
          for (var i = 0; i < cities.length; i++)
            DropdownMenuItem(
                value: i, child: Text(en ? cities[i].$2 : cities[i].$1)),
        ],
        onChanged: (i) {
          if (i != null && i >= 0) ref.read(placeProvider.notifier).city(i);
        },
      ),
      Wrap(spacing: 8, children: [
        TextButton.icon(
            icon: const Icon(Icons.my_location),
            label: Text(context.tr('useGps')),
            onPressed: () async {
              final ok = await ref.read(placeProvider.notifier).gps();
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.tr('gpsError'))));
              }
            }),
        TextButton.icon(
            icon: const Icon(Icons.calendar_month),
            label: Text(
                MaterialLocalizations.of(context).formatMediumDate(date)),
            onPressed: () async {
              final d = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100));
              if (d != null && mounted) setState(() => picked = d);
            }),
      ]),
      Card(
        color: emerald,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            for (final e in times.entries)
              DefaultTextStyle.merge(
                style: TextStyle(
                    fontSize: 18,
                    color: e.key == next ? gold : Colors.white,
                    fontWeight: e.key == next ? FontWeight.bold : null),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr(e.key)),
                        Text(_clock(e.value),
                            textDirection: TextDirection.ltr),
                      ]),
                ),
              ),
          ]),
        ),
      ),
      Text(context.tr('method'), textAlign: TextAlign.center),
    ]);
  }
}
