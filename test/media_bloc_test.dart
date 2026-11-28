import 'package:bloc_test/bloc_test.dart';
import 'package:fieldnote/bloc/media_bloc.dart';
import 'package:fieldnote/bloc/media_event.dart';
import 'package:fieldnote/bloc/media_state.dart';
import 'package:fieldnote/data/media_repository.dart';
import 'package:fieldnote/data/models/note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

class MockRepo extends Mock implements MediaRepository {}

void main() {
  late MockRepo repo;
  final note = Note(
    id: '1',
    title: 'Proyektor rusak',
    photo: 'photos/IMG_1.jpg',
    createdAt: DateTime(2026, 11, 23, 8, 30),
  );

  setUpAll(() => registerFallbackValue(ImageSource.camera));

  setUp(() {
    repo = MockRepo();
    // close() memanggil dispose(), jadi tiruan harus menyediakannya.
    when(() => repo.dispose()).thenAnswer((_) async {});
  });

  blocTest<MediaBloc, MediaState>(
    'NotesLoaded: memuat catatan dari repository',
    build: () {
      when(() => repo.rootPath()).thenAnswer((_) async => '/tmp/docs');
      when(() => repo.loadNotes()).thenAnswer((_) async => [note]);
      return MediaBloc(repo);
    },
    act: (bloc) => bloc.add(NotesLoaded()),
    expect: () => [
      const MediaState(status: MediaStatus.loading),
      MediaState(
        status: MediaStatus.success,
        rootPath: '/tmp/docs',
        notes: [note],
      ),
    ],
  );

  blocTest<MediaBloc, MediaState>(
    'PhotoRequested: pengguna membatalkan, saveNotes tidak dipanggil',
    build: () {
      when(() => repo.capturePhoto(any())).thenAnswer((_) async => null);
      return MediaBloc(repo);
    },
    act: (bloc) => bloc.add(PhotoRequested(ImageSource.camera)),
    expect: () => [
      const MediaState(status: MediaStatus.loading),
      const MediaState(status: MediaStatus.success),
    ],
    verify: (_) => verifyNever(() => repo.saveNotes(any())),
  );
}