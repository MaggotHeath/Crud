import 'package:flutter/foundation.dart';

class Note {
  final int? id;
  final String text;
  final String categoria;
  final DateTime? fecha ;
  

  Note({this.id, required this.text, this.fecha, required this.categoria});
  Map<String, dynamic> toMap() => {'id': id, 'text': text, 'fecha':fecha, 'categoria':categoria};
  factory Note.fromMap(Map<String, dynamic> m) =>
  Note(id: m['id'] as int?, text: m['text'] as String, fecha: m['date'], categoria: m['text']);
}