import 'dart:convert';
import 'package:my_notes_plus/src/models/note.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NoteService {
  static const _notesKey = 'notes';

  Future<List<Note>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesString = prefs.getString(_notesKey);
    if (notesString == null) {
      return [];
    }
    final List<dynamic> notesJson = jsonDecode(notesString);
    return notesJson.map((json) => Note.fromJson(json)).toList();
  }

  Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> notesJson =
        notes.map((note) => note.toJson()).toList();
    await prefs.setString(_notesKey, jsonEncode(notesJson));
  }
}
