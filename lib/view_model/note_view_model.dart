import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../model/note.dart';

class NoteViewModel extends ChangeNotifier {
  List<Note> _notes = [];
  List<Note> get notes => _notes;

  NoteViewModel() {
    loadNotes();
  }

  Future<File> get _localFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/notes.json');
  }

  Future<void> loadNotes() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) return;

      final contents = await file.readAsString();
      if (contents.isEmpty) return;

      final List jsonList = json.decode(contents);
      _notes = jsonList.map((e) => Note.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading notes: $e');
    }
  }

  Future<void> saveNotes() async {
    try {
      final file = await _localFile;
      final jsonList = _notes.map((n) => n.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      debugPrint('Error saving notes: $e');
    }
  }

  Future<void> addNote(String title, String content) async {
    final now = DateTime.now();
    final note = Note(
      id: now.millisecondsSinceEpoch.toString(),
      title: title,
      content: content,
      createdAt: now,
      updatedAt: now,
    );
    _notes.add(note);
    await saveNotes();
    notifyListeners();
  }

  Future<void> updateNote(String id, String title, String content) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return;

    _notes[index].title = title;
    _notes[index].content = content;
    _notes[index].updatedAt = DateTime.now();
    await saveNotes();
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await saveNotes();
    notifyListeners();
  }
}