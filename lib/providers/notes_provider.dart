import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../services/hive_service.dart';

enum NotesFilter { all, favorites }

class NotesProvider extends ChangeNotifier {
  List<Note> _allNotes = [];
  String _searchQuery = '';
  NotesFilter _filter = NotesFilter.all;

  List<Note> get filteredNotes {
    List<Note> notes = _allNotes;

    // Apply favorites filter
    if (_filter == NotesFilter.favorites) {
      notes = notes.where((n) => n.isFavorite).toList();
    }

    // Apply search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      notes = notes
          .where(
            (n) =>
                n.title.toLowerCase().contains(query) ||
                n.description.toLowerCase().contains(query),
          )
          .toList();
    }

    // Sort by pinned first,
    // then by most recently updated
    notes.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return notes;
  }

  String get searchQuery => _searchQuery;
  NotesFilter get filter => _filter;

  int get totalNotes => _allNotes.length;
  int get favoritesCount => _allNotes.where((n) => n.isFavorite).length;

  void loadNotes() {
    _allNotes = HiveService.getAllNotes();
    notifyListeners();
  }

  Future<void> addNote({
    required String title,
    required String description,
    required int colorIndex,
    bool isFavorite = false,
    bool isPinned = false,
  }) async {
    final now = DateTime.now();
    final note = Note(
      id: const Uuid().v4(),
      title: title,
      description: description,
      createdAt: now,
      updatedAt: now,
      colorIndex: colorIndex,
      isFavorite: isFavorite,
      isPinned: isPinned,
    );
    await HiveService.addNote(note);
    _allNotes = HiveService.getAllNotes();
    notifyListeners();
  }

  Future<void> updateNote({
    required Note note,
    required String title,
    required String description,
    required int colorIndex,
    required bool isFavorite,
    required bool isPinned,
  }) async {
    final updated = note.copyWith(
      title: title,
      description: description,
      colorIndex: colorIndex,
      isFavorite: isFavorite,
      isPinned: isPinned,
      updatedAt: DateTime.now(),
    );
    await HiveService.updateNote(updated);
    _allNotes = HiveService.getAllNotes();
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    await HiveService.deleteNote(id);
    _allNotes = HiveService.getAllNotes();
    notifyListeners();
  }

  Future<void> toggleFavorite(Note note) async {
    final updated = note.copyWith(
      isFavorite: !note.isFavorite,
      updatedAt: note.updatedAt, // keep original date
    );
    await HiveService.updateNote(updated);
    _allNotes = HiveService.getAllNotes();
    notifyListeners();
  }

  Future<void> togglePin(Note note) async {
    final updated = note.copyWith(
      isPinned: !note.isPinned,
      updatedAt: note.updatedAt, // keep original date
    );
    await HiveService.updateNote(updated);
    _allNotes = HiveService.getAllNotes();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(NotesFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
}
