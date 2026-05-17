import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/notes_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/note_card.dart';
import '../../widgets/empty_state.dart';
import 'add_edit_note_screen.dart';
import 'note_detail_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  bool _isSearchActive = false;
  late AnimationController _fabController;
  late Animation<double> _fabRotation;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabRotation = Tween<double>(begin: 0.0, end: 0.125).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.easeOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotesProvider>().loadNotes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fabController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchActive = !_isSearchActive;
      if (!_isSearchActive) {
        _searchController.clear();
        context.read<NotesProvider>().clearSearch();
      }
    });
  }

  Future<void> _confirmDelete(BuildContext context, String noteId) async {
    final notesProvider = context.read<NotesProvider>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);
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
    if (confirmed == true) {
      notesProvider.deleteNote(noteId);
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('Note deleted',
              style: GoogleFonts.poppins(color: Colors.white)),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: _isSearchActive
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                ),
                decoration: InputDecoration(
                  hintText: 'Search notes by title...',
                  border: InputBorder.none,
                  hintStyle: GoogleFonts.poppins(
                    color: isDark
                        ? const Color(0xFF6666AA)
                        : const Color(0xFFAAAABB),
                  ),
                  contentPadding: EdgeInsets.zero,
                  filled: false,
                ),
                onChanged: (q) =>
                    context.read<NotesProvider>().setSearchQuery(q),
              )
            : const Text('NoteNest'),
        actions: [
          // Search toggle
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Icon(
                _isSearchActive
                    ? Icons.close_rounded
                    : Icons.search_rounded,
                key: ValueKey(_isSearchActive),
              ),
            ),
            onPressed: _toggleSearch,
            tooltip: _isSearchActive ? 'Close search' : 'Search',
          ),
          // Theme toggle
          Consumer<ThemeProvider>(
            builder: (_, theme, __) => IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) => RotationTransition(
                  turns: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Icon(
                  theme.isDark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  key: ValueKey(theme.isDark),
                ),
              ),
              onPressed: theme.toggleTheme,
              tooltip: 'Toggle theme',
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats + Filter chips
          Consumer<NotesProvider>(
            builder: (_, notes, __) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats row
                    Row(
                      children: [
                        _StatChip(
                          label: '${notes.totalNotes} Notes',
                          icon: Icons.note_alt_rounded,
                          color: primary,
                        ),
                        const SizedBox(width: 10),
                        _StatChip(
                          label: '${notes.favoritesCount} Favorites',
                          icon: Icons.favorite_rounded,
                          color: Colors.redAccent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Filter chips
                    Row(
                      children: [
                        _FilterChip(
                          label: 'All',
                          isSelected:
                              notes.filter == NotesFilter.all,
                          onTap: () =>
                              notes.setFilter(NotesFilter.all),
                          color: primary,
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: '❤️ Favorites',
                          isSelected:
                              notes.filter == NotesFilter.favorites,
                          onTap: () =>
                              notes.setFilter(NotesFilter.favorites),
                          color: Colors.redAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          // Notes list
          Expanded(
            child: Consumer<NotesProvider>(
              builder: (_, notes, __) {
                final list = notes.filteredNotes;

                if (list.isEmpty) {
                  return EmptyState(
                    title: _isSearchActive
                        ? 'No Results Found'
                        : notes.filter == NotesFilter.favorites
                            ? 'No Favorites Yet'
                            : 'No Notes Yet',
                    subtitle: _isSearchActive
                        ? 'Try a different search term.'
                        : notes.filter == NotesFilter.favorites
                            ? 'Tap the ❤️ on any note to favorite it.'
                            : 'Tap the + button to create your first note.',
                    icon: _isSearchActive
                        ? Icons.search_off_rounded
                        : notes.filter == NotesFilter.favorites
                            ? Icons.favorite_border_rounded
                            : Icons.note_alt_outlined,
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 2; // Default for mobile
                    if (constraints.maxWidth > 1200) {
                      crossAxisCount = 5;
                    } else if (constraints.maxWidth > 900) {
                      crossAxisCount = 4;
                    } else if (constraints.maxWidth > 600) {
                      crossAxisCount = 3;
                    }
                    
                    return AnimationLimiter(
                      child: MasonryGridView.count(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                      final note = list[index];
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 375),
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: NoteCard(
                              note: note,
                              onTap: () {
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        NoteDetailScreen(note: note),
                                    transitionsBuilder:
                                        (_, animation, __, child) =>
                                            FadeTransition(
                                              opacity: animation,
                                              child: child,
                                            ),
                                    transitionDuration:
                                        const Duration(milliseconds: 300),
                                  ),
                                );
                              },
                              onDelete: () => _confirmDelete(context, note.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: RotationTransition(
        turns: _fabRotation,
        child: FloatingActionButton(
          heroTag: 'addNote',
          onPressed: () {
            final notesProvider = context.read<NotesProvider>();
            _fabController.forward().then((_) => _fabController.reverse());
            Navigator.of(context)
                .push(
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const AddEditNoteScreen(),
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
              notesProvider.loadNotes();
            });
          },
          child: const Icon(Icons.add_rounded, size: 28),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _StatChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? color
              : (isDark ? const Color(0xFF1E1E30) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? color
                : (isDark ? const Color(0xFF2A2A45) : const Color(0xFFDDDDF0)),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : [],
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : (isDark
                    ? const Color(0xFF8888AA)
                    : const Color(0xFF888899)),
          ),
        ),
      ),
    );
  }
}
