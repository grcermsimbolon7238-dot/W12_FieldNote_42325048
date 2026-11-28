import 'package:equatable/equatable.dart';

import '../data/models/note.dart';

enum MediaStatus { initial, loading, success, failure }

final class MediaState extends Equatable {
  const MediaState({
    this.status = MediaStatus.initial,
    this.notes = const [],
    this.rootPath = '',
    this.recordingNoteId,
    this.playingNoteId,
    this.error,
  });

  final MediaStatus status;
  final List<Note> notes;

  /// Folder documents, dipakai UI untuk menyusun path penuh dari path relatif.
  final String rootPath;
  final String? recordingNoteId;
  final String? playingNoteId;
  final String? error;

  bool get isRecording => recordingNoteId != null;

  static const Object _keep = Object();

  MediaState copyWith({
    MediaStatus? status,
    List<Note>? notes,
    String? rootPath,
    Object? recordingNoteId = _keep,
    Object? playingNoteId = _keep,
    Object? error = _keep,
  }) {
    return MediaState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      rootPath: rootPath ?? this.rootPath,
      recordingNoteId: identical(recordingNoteId, _keep)
          ? this.recordingNoteId
          : recordingNoteId as String?,
      playingNoteId: identical(playingNoteId, _keep)
          ? this.playingNoteId
          : playingNoteId as String?,
      error: identical(error, _keep) ? this.error : error as String?,
    );
  }

  @override
  List<Object?> get props =>
      [status, notes, rootPath, recordingNoteId, playingNoteId, error];
}