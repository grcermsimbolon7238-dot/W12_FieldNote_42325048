import 'package:equatable/equatable.dart';

class Note extends Equatable {
  const Note({
    required this.id,
    required this.title,
    required this.photo,
    this.audio,
    required this.createdAt,
  });

  final String id;
  final String title;

  /// Path RELATIF terhadap folder documents, misalnya "photos/IMG_123.jpg".
  final String photo;

  /// Path relatif rekaman suara, atau null jika belum ada rekaman.
  final String? audio;
  final DateTime createdAt;

  Note copyWith({String? audio}) {
    return Note(
      id: id,
      title: title,
      photo: photo,
      audio: audio ?? this.audio,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'photo': photo,
        'audio': audio,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        title: json['title'] as String,
        photo: json['photo'] as String,
        audio: json['audio'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  List<Object?> get props => [id, title, photo, audio, createdAt];
}