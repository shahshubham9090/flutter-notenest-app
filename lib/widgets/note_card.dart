import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/note_model.dart';
import '../providers/notes_provider.dart';
import '../screens/notes/add_edit_note_screen.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
  });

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
                    : Icons.edit_outlined),
                title: Text(note.isTrashed ? 'Restore Note' : 'Edit Note',
                    style: GoogleFonts.poppins()),
                onTap: () {
                  Navigator.pop(ctx);
                  if (note.isTrashed) {
                    notesProvider.restoreNote(note);
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditNoteScreen(note: note),
                    ),
                  );
                },
              ),
              if (!note.isTrashed)
                ListTile(
                  leading: Icon(note.isArchived
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined),
                  title: Text(
                      note.isArchived ? 'Unarchive Note' : 'Archive Note',
                      style: GoogleFonts.poppins()),
                  onTap: () {
                    notesProvider.archiveNote(note);
                    Navigator.pop(ctx);
                  },
                ),
              if (!note.isTrashed)
                ListTile(
                  leading: Icon(
                    note.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: note.isFavorite ? Colors.redAccent : null,
                  ),
                  title: Text(
                    note.isFavorite ? 'Remove Favorite' : 'Add to Favorites',
                    style: GoogleFonts.poppins(),
                  ),
                  onTap: () {
                    notesProvider.toggleFavorite(note);
                    Navigator.pop(ctx);
                  },
                ),
              ListTile(
                leading: Icon(
                  note.isPinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  color: note.isPinned
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                title: Text(
                  note.isPinned ? 'Unpin Note' : 'Pin Note',
                  style: GoogleFonts.poppins(),
                ),
                onTap: () {
                  notesProvider.togglePin(note);
                  Navigator.pop(ctx);
                },
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                    note.isTrashed
                        ? Icons.delete_forever_rounded
                        : Icons.delete_outline_rounded,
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
    final formattedDate = DateFormat('MMM d, y').format(note.updatedAt);
    final previewText =
        note.description.trim().isEmpty ? 'No description' : note.description;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: () => _showBottomSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (note.isPinned) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.push_pin_rounded,
                        size: 16, color: colorScheme.primary),
                  ],
                  if (note.isFavorite) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.favorite_rounded,
                        size: 16, color: Colors.redAccent),
                  ],
                ],
              ),
              const SizedBox(height: 7),
              Text(
                previewText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (note.labels.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: note.labels
                      .map((label) => Chip(
                            avatar: const Icon(Icons.label_outline_rounded,
                                size: 14),
                            label: Text(label),
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                formattedDate,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
