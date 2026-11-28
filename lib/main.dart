import 'package:flutter/material.dart';

import 'ui/pages/notes_page.dart';

void main() {
  runApp(const FieldNoteApp());
}

class FieldNoteApp extends StatelessWidget {
  const FieldNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FieldNote',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const NotesPage(),
    );
  }
}