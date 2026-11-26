import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/player.dart';

/// Salvataggio locale: un file JSON nella cartella documenti dell'app.
/// Nessun server, nessun account online.
class SaveRepository {
  static const _fileName = 'torre_salvataggi.json';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, _fileName));
  }

  Future<({List<PlayerCharacter> saves, String? activeId})> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return (saves: <PlayerCharacter>[], activeId: null);
      final data = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      final saves = (data['saves'] as List<dynamic>? ?? [])
          .map((e) => PlayerCharacter.fromJson(e as Map<String, dynamic>))
          .toList();
      return (saves: saves, activeId: data['activeId'] as String?);
    } catch (_) {
      // Un file rovinato non deve bloccare il gioco.
      return (saves: <PlayerCharacter>[], activeId: null);
    }
  }

  Future<void> save(List<PlayerCharacter> saves, String? activeId) async {
    final f = await _file();
    final data = {
      'version': 1,
      'activeId': activeId,
      'saves': saves.map((s) => s.toJson()).toList(),
    };
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(data));
    await tmp.rename(f.path);
  }
}
