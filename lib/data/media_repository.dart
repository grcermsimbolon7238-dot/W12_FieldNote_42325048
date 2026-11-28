import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'models/note.dart';

/// Satu-satunya tempat yang boleh menyentuh plugin dan berkas.
class MediaRepository {
  final ImagePicker _picker = ImagePicker();

  // Dibuat "malas" (saat pertama dipakai) supaya mudah diuji.
  AudioRecorder? _recorderInstance;
  AudioRecorder get _recorder => _recorderInstance ??= AudioRecorder();

  AudioPlayer? _playerInstance;
  AudioPlayer get _player => _playerInstance ??= AudioPlayer();

  StreamSubscription<PlayerState>? _playerSub;

  /// Path relatif rekaman yang sedang berjalan.
  String? _recordingRelative;

  // ---------- DIBERIKAN ----------
  Future<String> rootPath() async =>
      (await getApplicationDocumentsDirectory()).path;

  Future<File> _indexFile() async => File(p.join(await rootPath(), 'notes.json'));

  static String _two(int n) => n.toString().padLeft(2, '0');

  // ---------- TAHAP 1: foto dan indeks ----------
  Future<List<Note>> loadNotes() async {
    final file = await _indexFile();
    if (!await file.exists()) return [];
    final raw = await file.readAsString();
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Note.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveNotes(List<Note> notes) async {
    final file = await _indexFile();
    final data = notes.map((n) => n.toJson()).toList();
    await file.writeAsString(jsonEncode(data));
  }

  /// Mengembalikan null jika pengguna membatalkan.
  Future<Note?> capturePhoto(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1080,
      imageQuality: 80,
    );
    if (picked == null) return null;

    final root = await rootPath();
    await Directory(p.join(root, 'photos')).create(recursive: true);

    final now = DateTime.now();
    final ts = now.millisecondsSinceEpoch;
    final relative = p.join('photos', 'IMG_$ts.jpg');
    await File(picked.path).copy(p.join(root, relative));

    return Note(
      id: '$ts',
      title:
          'Laporan ${_two(now.day)}/${_two(now.month)} ${_two(now.hour)}:${_two(now.minute)}',
      photo: relative,
      createdAt: now,
    );
  }

  // ---------- TAHAP 2: rekam dan putar ----------
  /// false jika izin mikrofon ditolak.
  Future<bool> startRecording() async {
    if (!await _recorder.hasPermission()) return false;

    final root = await rootPath();
    await Directory(p.join(root, 'audio')).create(recursive: true);

    final relative =
        p.join('audio', 'memo_${DateTime.now().millisecondsSinceEpoch}.m4a');
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: p.join(root, relative),
    );
    _recordingRelative = relative;
    return true;
  }

  /// Mengembalikan path relatif rekaman, atau null jika gagal.
  Future<String?> stopRecording() async {
    final relative = _recordingRelative;
    _recordingRelative = null;
    final path = await _recorder.stop();
    return path != null ? relative : null;
  }

  Future<void> play(String relative, {required void Function() onCompleted}) async {
    await _playerSub?.cancel();
    final root = await rootPath();
    await _player.setFilePath(p.join(root, relative));
    _playerSub = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        onCompleted();
      }
    });
    unawaited(_player.play());
  }

  Future<void> stopPlayback() async {
    await _playerSub?.cancel();
    _playerSub = null;
    await _player.stop();
  }

  // ---------- TAHAP 3: hapus dan bersih-bersih ----------
  Future<void> deleteFile(String relative) async {
    final file = File(p.join(await rootPath(), relative));
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deleteFiles(Note note) async {
    await deleteFile(note.photo);
    if (note.audio != null) {
      await deleteFile(note.audio!);
    }
  }

  Future<void> dispose() async {
    await _playerSub?.cancel();
    _playerSub = null;
    await _playerInstance?.dispose();
    await _recorderInstance?.dispose();
  }
}