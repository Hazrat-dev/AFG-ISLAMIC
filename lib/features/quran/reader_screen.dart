import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../../core/localization/strings.dart';
import 'data.dart';

const reciters = {
  'Alafasy_128kbps': 'Alafasy',
  'Husary_128kbps': 'Husary',
  'Abdul_Basit_Murattal_192kbps': 'Abdul Basit',
};

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.surah, required this.ayah});
  final int surah, ayah;
  @override
  ConsumerState<ReaderScreen> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<ReaderScreen> {
  final player = AudioPlayer();
  final scroll = ItemScrollController();
  final positions = ItemPositionsListener.create();
  late final StreamSubscription<PlayerState> sub;
  String reciter = reciters.keys.first;
  int? current;
  int count = 0;
  bool repeat = false;

  @override
  void initState() {
    super.initState();
    positions.itemPositions.addListener(_track);
    sub = player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed &&
          current != null &&
          current! < count) {
        _play(current! + 1);
      }
      if (mounted) setState(() {});
    });
  }

  void _track() {
    final seen = positions.itemPositions.value
        .where((p) => p.itemTrailingEdge > 0)
        .map((p) => p.index);
    if (seen.isEmpty) return;
    final first = seen.reduce((a, b) => a < b ? a : b);
    ref.read(libraryProvider.notifier).visit(widget.surah, first + 1);
  }

  Future<void> _play(int ayah) async {
    current = ayah;
    final file = '${widget.surah.toString().padLeft(3, '0')}'
        '${ayah.toString().padLeft(3, '0')}.mp3';
    try {
      await player.setUrl('https://everyayah.com/data/$reciter/$file');
      await player.setLoopMode(repeat ? LoopMode.one : LoopMode.off);
      if (scroll.isAttached) {
        scroll.scrollTo(
            index: ayah - 1, duration: const Duration(milliseconds: 300));
      }
      player.play();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.tr('audioError'))));
      }
    }
  }

  @override
  void dispose() {
    positions.itemPositions.removeListener(_track);
    sub.cancel();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lib = ref.watch(libraryProvider);
    final notifier = ref.read(libraryProvider.notifier);
    final lang = Localizations.localeOf(context).languageCode;
    final all = ref.watch(quranProvider).valueOrNull;
    if (all == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final s = all[widget.surah - 1];
    count = s.verses.length;
    return Scaffold(
      appBar: AppBar(title: Text(s.name), actions: [
        PopupMenuButton<int>(
          icon: const Icon(Icons.format_list_numbered),
          onSelected: (i) => scroll.jumpTo(index: i),
          itemBuilder: (_) => [
            for (var i = 0; i < count; i++)
              PopupMenuItem(value: i, child: Text('${i + 1}')),
          ],
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.record_voice_over),
          initialValue: reciter,
          onSelected: (v) {
            setState(() => reciter = v);
            player.stop();
          },
          itemBuilder: (_) => [
            for (final r in reciters.entries)
              PopupMenuItem(value: r.key, child: Text(r.value)),
          ],
        ),
        IconButton(
          icon: Icon(repeat ? Icons.repeat_one_on : Icons.repeat_one),
          onPressed: () {
            setState(() => repeat = !repeat);
            player.setLoopMode(repeat ? LoopMode.one : LoopMode.off);
          },
        ),
      ]),
      body: Column(children: [
        Slider(
            min: 20,
            max: 48,
            value: lib.fontSize,
            onChanged: notifier.resize),
        Expanded(
          child: ScrollablePositionedList.builder(
            itemScrollController: scroll,
            itemPositionsListener: positions,
            initialScrollIndex: (widget.ayah - 1).clamp(0, count - 1),
            itemCount: count,
            itemBuilder: (context, i) {
              final k = '${s.id}:${i + 1}';
              final playing = current == i + 1 && player.playing;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(s.verses[i]['ar']!,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                                fontSize: lib.fontSize, height: 2)),
                        if (lang != 'ar') Text(s.verses[i][lang]!),
                        Row(children: [
                          Text(k),
                          const Spacer(),
                          IconButton(
                              icon: Icon(
                                  playing ? Icons.pause : Icons.play_arrow),
                              onPressed: () {
                                if (playing) {
                                  player.pause();
                                } else if (current == i + 1 &&
                                    player.processingState ==
                                        ProcessingState.ready) {
                                  player.play();
                                } else {
                                  _play(i + 1);
                                }
                              }),
                          IconButton(
                              icon: Icon(lib.bookmarks.contains(k)
                                  ? Icons.bookmark
                                  : Icons.bookmark_border),
                              onPressed: () => notifier.bookmark(k)),
                          IconButton(
                              icon: Icon(lib.favorites.contains(k)
                                  ? Icons.favorite
                                  : Icons.favorite_border),
                              onPressed: () => notifier.favorite(k)),
                        ]),
                      ]),
                ),
              );
            },
          ),
        ),
        const Padding(
            padding: EdgeInsets.all(6),
            child: Text(
                'quranenc.com: Badkhashani (fa), Rowwad (en). Zakaria Abulsalam (ps).',
                style: TextStyle(fontSize: 10))),
      ]),
    );
  }
}
