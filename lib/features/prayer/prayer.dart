import 'package:adhan/adhan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/services/settings.dart';

const cities = [
  ('کابل', 'Kabul', 34.5553, 69.2075),
  ('کندهار', 'Kandahar', 31.6289, 65.7372),
  ('هرات', 'Herat', 34.3529, 62.2040),
  ('مزار شریف', 'Mazar-i-Sharif', 36.7069, 67.1147),
  ('جلال‌آباد', 'Jalalabad', 34.4265, 70.4515),
  ('کندز', 'Kunduz', 36.7286, 68.8681),
  ('غزنی', 'Ghazni', 33.5536, 68.4269),
  ('خوست', 'Khost', 33.3395, 69.9202),
  ('بامیان', 'Bamyan', 34.8100, 67.8212),
  ('فیض‌آباد', 'Faizabad', 37.1166, 70.5800),
  ('گردیز', 'Gardez', 33.5974, 69.2257),
  ('لشکرگاه', 'Lashkar Gah', 31.5938, 64.3716),
];

/// city == -1 means the saved GPS position.
class Place {
  const Place(this.city, this.lat, this.lng);
  final int city;
  final double lat, lng;
}

class PlaceNotifier extends Notifier<Place> {
  @override
  Place build() {
    final p = ref.read(prefsProvider);
    final i = p.getInt('city') ?? 0;
    if (i < 0) {
      return Place(-1, p.getDouble('lat')!, p.getDouble('lng')!);
    }
    return Place(i, cities[i].$3, cities[i].$4);
  }

  void city(int i) {
    ref.read(prefsProvider).setInt('city', i);
    state = Place(i, cities[i].$3, cities[i].$4);
  }

  Future<bool> gps() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return false;
      }
      final pos = await Geolocator.getCurrentPosition();
      final p = ref.read(prefsProvider);
      await p.setDouble('lat', pos.latitude);
      await p.setDouble('lng', pos.longitude);
      await p.setInt('city', -1);
      state = Place(-1, pos.latitude, pos.longitude);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final placeProvider =
    NotifierProvider<PlaceNotifier, Place>(PlaceNotifier.new);

/// Afghanistan cities are always UTC+4:30; GPS uses the phone's time zone.
Duration offsetFor(Place place, DateTime date) => place.city >= 0
    ? const Duration(hours: 4, minutes: 30)
    : DateTime(date.year, date.month, date.day, 12).timeZoneOffset;

Map<String, DateTime> prayerTimes(Place place, DateTime date) {
  final params = CalculationMethod.karachi.getParameters()
    ..madhab = Madhab.hanafi;
  final t = PrayerTimes(
    Coordinates(place.lat, place.lng),
    DateComponents.from(date),
    params,
    utcOffset: offsetFor(place, date),
  );
  return {
    'fajr': t.fajr,
    'sunrise': t.sunrise,
    'dhuhr': t.dhuhr,
    'asr': t.asr,
    'maghrib': t.maghrib,
    'isha': t.isha,
  };
}
