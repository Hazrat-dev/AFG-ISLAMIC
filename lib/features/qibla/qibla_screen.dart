import 'dart:async';
import 'dart:math';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../../core/localization/strings.dart';
import '../prayer/prayer.dart';

/// Compass heading of the phone's top edge, in radians from magnetic north.
double heading(List<double> a, List<double> m) {
  List<double> cross(List<double> u, List<double> v) => [
        u[1] * v[2] - u[2] * v[1],
        u[2] * v[0] - u[0] * v[2],
        u[0] * v[1] - u[1] * v[0],
      ];
  double length(List<double> v) =>
      sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
  final east = cross(m, a);
  final north = cross(a, east);
  return atan2(east[1] / length(east), north[1] / length(north));
}

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});
  @override
  ConsumerState<QiblaScreen> createState() => _QiblaState();
}

class _QiblaState extends ConsumerState<QiblaScreen> {
  final subs = <StreamSubscription<dynamic>>[];
  List<double>? a, m;
  bool failed = false;

  List<double> _smooth(List<double>? old, List<double> v) => old == null
      ? v
      : [for (var i = 0; i < 3; i++) old[i] * 0.85 + v[i] * 0.15];

  void _fail(Object _) => setState(() => failed = true);

  @override
  void initState() {
    super.initState();
    subs.add(accelerometerEventStream().listen(
        (e) => a = _smooth(a, [e.x, e.y, e.z]),
        onError: _fail));
    subs.add(magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval)
        .listen((e) => setState(() => m = _smooth(m, [e.x, e.y, e.z])),
            onError: _fail));
  }

  @override
  void dispose() {
    for (final s in subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final place = ref.watch(placeProvider);
    final qibla = Qibla(Coordinates(place.lat, place.lng)).direction;
    final ready = !failed && a != null && m != null;
    final turn = ready ? qibla * pi / 180 - heading(a!, m!) : 0.0;
    return ListView(padding: const EdgeInsets.all(24), children: [
      Text('${context.tr('qiblaAngle')}: ${qibla.toStringAsFixed(1)}°',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 32),
      if (ready && turn.isFinite)
        Transform.rotate(
            angle: turn,
            child: Icon(Icons.navigation, size: 220, color: Theme.of(context).colorScheme.primary))
      else
        Text(context.tr('noSensor'), textAlign: TextAlign.center),
      const SizedBox(height: 32),
      Text(context.tr('compassHint'), textAlign: TextAlign.center),
    ]);
  }
}
