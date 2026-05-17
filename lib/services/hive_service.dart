import 'package:hive_flutter/hive_flutter.dart';
import '../models/note_model.dart';

class HiveService {
  static const String _boxName = 'notes';
  static Box<Note>? _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(NoteAdapter());
    }
    _box = await Hive.openBox<Note>(_boxName);
  }

  static Box<Note> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('Hive box is not open. Call HiveService.init() first.');
    }
    return _box!;
  }

  static Future<void> addNote(Note note) async {
    await box.put(note.id, note);
  }

  static Future<void> updateNote(Note note) async {
    await box.put(note.id, note);
  }

  static Future<void> deleteNote(String id) async {
    await box.delete(id);
  }

  static List<Note> getAllNotes() {
    return box.values.toList();
  }

  static Future<void> close() async {
    await _box?.close();
  }
}
