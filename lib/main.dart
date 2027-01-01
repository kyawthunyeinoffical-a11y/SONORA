
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SonoraApp());
}

class SonoraApp extends StatelessWidget {
  const SonoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SONORA',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF080B12),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFB9A7FF),
          surface: Color(0xFF151827),
        ),
      ),
      home: const MusicHome(),
    );
  }
}

class MusicHome extends StatefulWidget {
  const MusicHome({super.key});

  @override
  State<MusicHome> createState() => _MusicHomeState();
}

class _MusicHomeState extends State<MusicHome> {
  final audioQuery = OnAudioQuery();
  final player = AudioPlayer();

  List<SongModel> songs = [];
  bool loading = true;
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();
    loadSongs();
  }

  Future<void> loadSongs() async {
    try {
      bool permission = await audioQuery.permissionsStatus();
      if (!permission) {
        permission = await audioQuery.permissionsRequest();
      }

      if (permission) {
        songs = await audioQuery.querySongs(
          sortType: SongSortType.TITLE,
          orderType: OrderType.ASC_OR_SMALLER,
        );
      }
    } catch (e) {
      debugPrint('Music loading error: $e');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> playSong(int index) async {
    try {
      await player.setFilePath(songs[index].data);
      await player.play();
    } catch (e) {
      debugPrint('Playback error: $e');
    }
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Widget glass({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.12),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: glow(const Color(0xFF7855FF)),
          ),
          Positioned(
            bottom: 100,
            left: -130,
            child: glow(const Color(0xFF245FAD)),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.graphic_eq_rounded,
                        color: Color(0xFFC7B7FF),
                        size: 32,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'SONORA',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: loadSongs,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: IndexedStack(
                    index: selectedTab,
                    children: [
                      homePage(),
                      libraryPage(),
                    ],
                  ),
                ),

                miniPlayer(),

                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
                  child: glass(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceAround,
                      children: [
                        navItem(Icons.home_rounded, 'Home', 0),
                        navItem(Icons.library_music_rounded,
                            'Library', 1),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget glow(Color color) {
    return Container(
      width: 250,
      height: 250,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 100,
            spreadRadius: 40,
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      children: [
        const SizedBox(height: 20),
        const Text(
          'YOUR MUSIC.',
          style: TextStyle(
            color: Color(0xFFB9A7FF),
            letterSpacing: 3,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Feel every beat.',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 25),

        glass(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.headphones_rounded,
                size: 35,
                color: Color(0xFFC8B9FF),
              ),
              const SizedBox(height: 15),
              const Text(
                'YOUR COLLECTION',
                style: TextStyle(
                  letterSpacing: 2,
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${songs.length} Songs',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Your music. Your world. Offline.',
                style: TextStyle(color: Colors.white60),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recently Added',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${songs.length} TRACKS',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        if (loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(),
            ),
          )
        else if (songs.isEmpty)
          glass(
            child: const Center(
              child: Text(
                'No music found.\nAdd music to your phone.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ),
          )
        else
          ...songs.map((song) {
            final index = songs.indexOf(song);
            return songTile(song, index);
          }),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget libraryPage() {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'Your Library',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${songs.length} songs available offline',
          style: const TextStyle(color: Colors.white60),
        ),
        const SizedBox(height: 24),
        ...songs.map((song) {
          return songTile(song, songs.indexOf(song));
        }),
      ],
    );
  }

  Widget songTile(SongModel song, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: glass(
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 12,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: QueryArtworkWidget(
                id: song.id,
                type: ArtworkType.AUDIO,
                nullArtworkWidget: Container(
                  width: 48,
                  height: 48,
                  color: const Color(0xFF29253D),
                  child: const Icon(
                    Icons.music_note_rounded,
                    color: Color(0xFFC8B9FF),
                  ),
                ),
                artworkWidth: 48,
                artworkHeight: 48,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    song.artist ?? 'Unknown Artist',
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => playSong(index),
              icon: const Icon(
                Icons.play_circle_fill_rounded,
                color: Color(0xFFC8B9FF),
                size: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget miniPlayer() {
    return StreamBuilder<PlayerState>(
      stream: player.playerStateStream,
      builder: (context, snapshot) {
        final playing = snapshot.data?.playing ?? false;

        return StreamBuilder<SequenceState?>(
          stream: player.sequenceStateStream,
          builder: (context, sequence) {
            final title =
                sequence.data?.currentSource?.tag is SongModel
                    ? (sequence.data!.currentSource!.tag as SongModel)
                        .title
                    : 'Choose your music';

            return glass(
              padding: const EdgeInsets.all(13),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.album_rounded,
                        size: 35,
                        color: Color(0xFFC8B9FF),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          if (playing) {
                            await player.pause();
                          } else {
                            await player.play();
                          }
                        },
                        icon: Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 32,
                          color: const Color(0xFFC8B9FF),
                        ),
                      ),
                    ],
                  ),
                  StreamBuilder<Duration>(
                    stream: player.positionStream,
                    builder: (context, position) {
                      final duration =
                          player.duration ?? Duration.zero;
                      final current =
                          position.data ?? Duration.zero;

                      return Slider(
                        value: duration.inMilliseconds > 0
                            ? current.inMilliseconds
                                .clamp(0, duration.inMilliseconds)
                                .toDouble()
                            : 0,
                        max: duration.inMilliseconds > 0
                            ? duration.inMilliseconds.toDouble()
                            : 1,
                        onChanged: (value) {
                          player.seek(
                            Duration(milliseconds: value.toInt()),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget navItem(IconData icon, String label, int index) {
    final active = selectedTab == index;

    return InkWell(
      onTap: () => setState(() => selectedTab = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active
                  ? const Color(0xFFC8B9FF)
                  : Colors.white54,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: active
                    ? const Color(0xFFC8B9FF)
                    : Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
