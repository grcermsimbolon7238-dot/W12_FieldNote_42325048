import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/media_bloc.dart';
import '../../bloc/media_event.dart';
import '../../bloc/media_state.dart';

class RecordButton extends StatelessWidget {
  const RecordButton({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MediaBloc, MediaState>(
      buildWhen: (prev, curr) => prev.recordingNoteId != curr.recordingNoteId,
      builder: (context, state) {
        final thisRecording = state.recordingNoteId == noteId;
        final otherRecording = state.isRecording && !thisRecording;
        return IconButton(
          tooltip: thisRecording ? 'Berhenti merekam' : 'Rekam suara',
          icon: Icon(
            thisRecording ? Icons.stop_circle : Icons.mic,
            color: thisRecording ? Colors.red : null,
          ),
          onPressed: otherRecording
              ? null
              : () => context.read<MediaBloc>().add(RecordToggled(noteId)),
        );
      },
    );
  }
}