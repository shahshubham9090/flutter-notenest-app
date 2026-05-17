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

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Note?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'This action cannot be undone.',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text('Delete',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<NotesProvider>().deleteNote(note.id);
      Navigator.of(context)
          .popUntil((route) => route.settings.name == null || route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient =
        AppTheme.noteGradients[note.colorIndex % AppTheme.noteGradients.length];
    final accent =
        AppTheme.noteColors[note.colorIndex % AppTheme.noteColors.length];
    final createdFmt = DateFormat('MMMM d, yyyy • h:mm a').format(note.createdAt);
    final updatedFmt = DateFormat('MMMM d, yyyy • h:mm a').format(note.updatedAt);

    return Scaffold(
      body: Hero(
        tag: 'note_${note.id}',
        child: Material(
          type: MaterialType.transparency,
          child: CustomScrollView(
            slivers: [
          // Colored collapsing header
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              title: Text(
                note.title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Icon(
                      Icons.format_quote_rounded,
                      size: 80,
                      color: Colors.white.withOpacity(0.15),
                    ),
                  ),
                ),
              ),
            ),
            backgroundColor: accent,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              // Pin
              Consumer<NotesProvider>(
                builder: (_, notesP, __) {
                  final currentNote = notesP.filteredNotes
                      .where((n) => n.id == note.id)
                      .firstOrNull;
                  final isPinned = currentNote?.isPinned ?? note.isPinned;
                  return IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: Icon(
                        isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        key: ValueKey(isPinned),
                        color: Colors.white,
                      ),
                    ),
                    onPressed: () => notesP.togglePin(note),
                  );
                },
              ),
              // Favorite
              Consumer<NotesProvider>(
                builder: (_, notesP, __) {
                  // Get current state from provider
                  final currentNote = notesP.filteredNotes
                      .where((n) => n.id == note.id)
                      .firstOrNull;
                  final isFav = currentNote?.isFavorite ?? note.isFavorite;
                  return IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        key: ValueKey(isFav),
                        color: Colors.white,
                      ),
                    ),
                    onPressed: () => notesP.toggleFavorite(note),
                  );
                },
              ),
              // Edit
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: Colors.white),
                onPressed: () {
                  Navigator.of(context)
                      .push(
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) =>
                          AddEditNoteScreen(note: note),
                      transitionsBuilder: (_, animation, __, child) =>
                          SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 1),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                            parent: animation, curve: Curves.easeOutCubic)),
                        child: child,
                      ),
                      transitionDuration: const Duration(milliseconds: 400),
                    ),
                  )
                      .then((_) {
                    if (context.mounted) {
                      context.read<NotesProvider>().loadNotes();
                      Navigator.pop(context);
                    }
                  });
                },
              ),
              // Delete
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.white),
                onPressed: () => _confirmDelete(context),
              ),
              const SizedBox(width: 4),
            ],
          ),
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E1E30)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF2A2A45)
                            : const Color(0xFFEEEEFF),
                      ),
                    ),
                    child: Column(
                      children: [
                        _DateRow(
                          icon: Icons.add_circle_outline_rounded,
                          label: 'Created',
                          value: createdFmt,
                          color: accent,
                        ),
                        const SizedBox(height: 8),
                        _DateRow(
                          icon: Icons.edit_calendar_rounded,
                          label: 'Updated',
                          value: updatedFmt,
                          color: accent,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Description
                  Text(
                    'Content',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? const Color(0xFF8888AA)
                          : const Color(0xFF888899),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E1E30)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF2A2A45)
                            : const Color(0xFFEEEEFF),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withOpacity(0.07),
                          blurRadius: 20,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Text(
                      note.description.isEmpty
                          ? 'No description provided.'
                          : note.description,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: isDark
                            ? const Color(0xFFCCCCEE)
                            : const Color(0xFF333355),
                        height: 1.7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _DateRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, size: 16, color: color.withOpacity(0.7)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFF8888AA) : const Color(0xFF888899),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color:
                  isDark ? const Color(0xFFCCCCEE) : const Color(0xFF333355),
            ),
          ),
        ),
      ],
    );
  }
}
