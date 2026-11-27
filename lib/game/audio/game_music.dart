import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// I brani del gioco, in assets/game/audio/ (un file mp3 per brano).
enum MusicTrack { citta, torre, combattimento }

/// Musica di sottofondo: un brano alla volta, in loop.
/// Se un file manca o l'audio non funziona, il gioco va avanti in silenzio.
class GameMusic {
  GameMusic._();

  static final AudioPlayer _player = AudioPlayer();
  static MusicTrack? _current;
  static bool _loaded = false;

  /// Musica accesa o spenta (salvata in un piccolo file di impostazioni).
  static final ValueNotifier<bool> enabled = ValueNotifier(true);

  static const double _volume = 0.45;

  static Future<File> _settingsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'torre_impostazioni.json'));
  }

  static Future<void> _loadSettings() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final f = await _settingsFile();
      if (await f.exists()) {
        final data = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        enabled.value = data['music'] as bool? ?? true;
      }
    } catch (_) {
      // Impostazioni illeggibili: si tiene la musica accesa.
    }
  }

  /// Avvia [track] se non sta già suonando.
  static Future<void> play(MusicTrack track) async {
    await _loadSettings();
    if (_current == track) return;
    _current = track;
    if (!enabled.value) return;
    await _start(track);
  }

  static Future<void> _start(MusicTrack track) async {
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('game/audio/${track.name}.mp3'), volume: _volume);
    } catch (e) {
      debugPrint('Musica non disponibile: $e');
    }
  }

  static Future<void> setEnabled(bool on) async {
    await _loadSettings();
    enabled.value = on;
    try {
      if (on) {
        final t = _current;
        if (t != null) await _start(t);
      } else {
        await _player.stop();
      }
      final f = await _settingsFile();
      await f.writeAsString(jsonEncode({'music': on}));
    } catch (e) {
      debugPrint('Impostazione musica non salvata: $e');
    }
  }
}
