import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:path/path.dart' as p;

import '../../bloc/media_bloc.dart';
import '../../bloc/media_event.dart';
import '../../bloc/media_state.dart';
import '../../data/media_repository.dart';
import '../../data/models/note.dart';
import '../widgets/record_button.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MediaBloc(MediaRepository())..add(NotesLoaded()),
      child: const _NotesView(),
    );
  }
}

class _NotesView extends StatelessWidget {
  const _NotesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FieldNote')),
      body: BlocConsumer<MediaBloc, MediaState>(
        listenWhen: (prev, curr) => curr.error != null && curr.error != prev.error,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.error ?? 'Error')));
        },
        builder: (context, state) {
          if (state.status == MediaStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.notes.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada catatan. Tekan tombol "Foto" untuk membuat laporan.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: state.notes.length,
            itemBuilder: (context, index) {
              final note = state.notes[state.notes.length - 1 - index];
              return _NoteCard(note: note, state: state);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _chooseSource(context),
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Foto'),
      ),
    );
  }

  void _chooseSource(BuildContext context) {
    // Ambil bloc sekarang: bottom sheet berada di luar BlocProvider.
    final bloc = context.read<MediaBloc>();
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () {
                Navigator.pop(sheetContext);
                bloc.add(PhotoRequested(ImageSource.camera));
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () {
                Navigator.pop(sheetContext);
                bloc.add(PhotoRequested(ImageSource.gallery));
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.state});

  final Note note;
  final MediaState state;

  @override
  Widget build(BuildContext context) {
    final isPlaying = state.playingNoteId == note.id;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Path penuh disusun saat runtime dari path relatif.
          Image.file(
            File(p.join(state.rootPath, note.photo)),
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox(
              height: 200,
              child: Center(child: Icon(Icons.broken_image)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(note.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  note.createdAt.toString().substring(0, 16),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                RecordButton(noteId: note.id),
                if (note.audio != null)
                  IconButton(
                    tooltip: isPlaying ? 'Hentikan' : 'Putar rekaman',
                    icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle),
                    onPressed: state.isRecording
                        ? null
                        : () => context.read<MediaBloc>().add(PlayToggled(note.id)),
                  ),
                const Spacer(),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: state.recordingNoteId == note.id
                      ? null
                      : () => _confirmDelete(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    // Ambil bloc sebelum await agar tidak memakai context setelah jeda.
    final bloc = context.read<MediaBloc>();
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Hapus catatan?'),
            content: Text(
                '"${note.title}" beserta foto dan rekamannya akan dihapus.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
        ) ??
        false;
    if (confirmed) bloc.add(NoteDeleted(note.id));
  }
}