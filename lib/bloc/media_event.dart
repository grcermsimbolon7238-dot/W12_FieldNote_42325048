import 'package:image_picker/image_picker.dart';

sealed class MediaEvent {}

/// Memuat semua catatan dari notes.json.
final class NotesLoaded extends MediaEvent {}

/// Pengguna ingin menambah foto dari kamera atau galeri.
final class PhotoRequested extends MediaEvent {
  PhotoRequested(this.source);
  final ImageSource source;
}

/// Mulai atau berhenti merekam suara untuk satu catatan.
final class RecordToggled extends MediaEvent {
  RecordToggled(this.noteId);
  final String noteId;
}

/// Putar atau hentikan rekaman suara milik satu catatan.
final class PlayToggled extends MediaEvent {
  PlayToggled(this.noteId);
  final String noteId;
}

/// Pemutaran selesai dengan sendirinya.
final class PlaybackFinished extends MediaEvent {}

/// Pengguna menghapus satu catatan beserta file-nya.
final class NoteDeleted extends MediaEvent {
  NoteDeleted(this.noteId);
  final String noteId;
}