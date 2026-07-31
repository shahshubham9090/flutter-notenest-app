import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/note_model.dart';
import '../../providers/notes_provider.dart';
import '../../theme/app_theme.dart';
import 'add_edit_note_screen.dart';

class NoteDetailScreen extends StatelessWidget {
  final Note note;

  const NoteDetailScreen({super.key, required this.note});

  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final notesProvider = context.read<NotesProvider>();
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.black12,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(note.isTrashed
                    ? Icons.restore_rounded
                    : note.isArchived
                        ? Icons.unarchive_outlined
                        : Icons.archive_outlined),
                title: Text(
                  note.isTrashed
                      ? 'Restore Note'
                      : note.isArchived
                          ? 'Unarchive Note'
                          : 'Archive Note',
                  style: GoogleFonts.poppins(),
                ),
                onTap: () {
                  if (note.isTrashed) {
                    notesProvider.restoreNote(note);
                  } else {
                    notesProvider.archiveNote(note);
                  }
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: Colors.redAccent),
                title: Text(
                  note.isTrashed ? 'Delete Permanently' : 'Move to Trash',
                  style: GoogleFonts.poppins(color: Colors.redAccent),
                ),
                onTap: () {
                  if (note.isTrashed) {
                    notesProvider.deleteNote(note.id);
                  } else {
                    notesProvider.moveToTrash(note);
                  }
                  Navigator.pop(ctx);
                  Navigator.pop(context); // Go back to list
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Listen to updates for this specific note
    final currentNote =
        context.select<NotesProvider, Note?>((p) => p.findById(note.id));

    if (currentNote == null) {
      return const Scaffold(body: Center(child: Text('Note deleted')));
    }

    final colorList =
        isDark ? AppTheme.noteColorsDark : AppTheme.noteColorsLight;
    final bgColor = currentNote.colorIndex < colorList.length
        ? colorList[currentNote.colorIndex]
        : theme.colorScheme.surface;

    final createdFmt =
        DateFormat('MMMM d, yyyy • h:mm a').format(currentNote.createdAt);
    final updatedFmt =
        DateFormat('MMMM d, yyyy • h:mm a').format(currentNote.updatedAt);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              currentNote.isPinned
                  ? Icons.push_pin_rounded
                  : Icons.push_pin_outlined,
              color: currentNote.isPinned
                  ? colorScheme.primary
                  : colorScheme.onSurface,
            ),
            onPressed: () =>
                context.read<NotesProvider>().togglePin(currentNote),
            tooltip: currentNote.isPinned ? 'Unpin' : 'Pin',
          ),
          IconButton(
            icon: Icon(
              currentNote.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: currentNote.isFavorite
                  ? Colors.redAccent
                  : colorScheme.onSurface,
            ),
            onPressed: () =>
                context.read<NotesProvider>().toggleFavorite(currentNote),
            tooltip: currentNote.isFavorite ? 'Remove favorite' : 'Favorite',
          ),
          IconButton(
            icon: Icon(Icons.more_vert_rounded, color: colorScheme.onSurface),
            onPressed: () => _showBottomSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentNote.title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  Text(
                    'Edited $updatedFmt',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withOpacity(0.8),
                    ),
                  ),
                  Text(
                    'Created $createdFmt',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
              if (currentNote.labels.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: currentNote.labels
                      .map((label) => Chip(
                            avatar: const Icon(Icons.label_outline_rounded,
                                size: 16),
                            label: Text(label),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 32),
              Text(
                currentNote.description.isEmpty
                    ? 'No description'
                    : currentNote.description,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  color: colorScheme.onSurface.withOpacity(0.85),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddEditNoteScreen(note: currentNote),
            ),
          );
        },
        child: const Icon(Icons.edit_outlined),
      ),
    );
  }
}
