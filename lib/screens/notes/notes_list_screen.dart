import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notes_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/note_card.dart';
import '../../widgets/empty_state.dart';
import '../auth/login_screen.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: _isSearchActive
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'Search your notes...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintStyle: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  contentPadding: EdgeInsets.zero,
                  filled: false,
                ),
                onChanged: (q) =>
                    context.read<NotesProvider>().setSearchQuery(q),
              )
            : Text(_viewTitle(context.watch<NotesProvider>().view)),
        actions: [
          IconButton(
            icon: Icon(
              _isSearchActive ? Icons.close_rounded : Icons.search_rounded,
            ),
            onPressed: _toggleSearch,
            tooltip: _isSearchActive ? 'Close search' : 'Search',
          ),
          Consumer<NotesProvider>(
            builder: (_, notes, __) => PopupMenuButton<NotesView>(
              tooltip: 'Note folders',
              icon: Icon(_viewIcon(notes.view)),
              onSelected: notes.setView,
              itemBuilder: (context) => [
                _viewMenuItem(
                    NotesView.notes, notes.view, Icons.notes_rounded, 'Notes'),
                _viewMenuItem(NotesView.archive, notes.view,
                    Icons.archive_outlined, 'Archive'),
                _viewMenuItem(NotesView.trash, notes.view,
                    Icons.delete_outline_rounded, 'Trash'),
              ],
            ),
          ),
          Consumer<ThemeProvider>(
            builder: (_, themeProvider, __) =>
                PopupMenuButton<AppThemePreference>(
              tooltip: 'Theme',
              icon: Icon(_themeIcon(themeProvider.themePreference)),
              onSelected: themeProvider.setThemePreference,
              itemBuilder: (context) => [
                _themeMenuItem(
                  preference: AppThemePreference.system,
                  selectedPreference: themeProvider.themePreference,
                  icon: Icons.phone_android_rounded,
                  label: 'System',
                ),
                _themeMenuItem(
                  preference: AppThemePreference.light,
                  selectedPreference: themeProvider.themePreference,
                  icon: Icons.light_mode_rounded,
                  label: 'Light',
                ),
                _themeMenuItem(
                  preference: AppThemePreference.dark,
                  selectedPreference: themeProvider.themePreference,
                  icon: Icons.dark_mode_rounded,
                  label: 'Dark',
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            tooltip: 'Logout',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter chips
          Consumer<NotesProvider>(
            builder: (_, notes, __) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All Notes',
                      isSelected: notes.filter == NotesFilter.all,
                      onTap: () => notes.setFilter(NotesFilter.all),
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Favorites',
                      isSelected: notes.filter == NotesFilter.favorites,
                      onTap: () => notes.setFilter(NotesFilter.favorites),
                      color: Colors.redAccent,
                    ),
                    if (notes.availableLabels.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      PopupMenuButton<String?>(
                        tooltip: 'Filter by label',
                        onSelected: notes.setLabelFilter,
                        itemBuilder: (context) => [
                          CheckedPopupMenuItem<String?>(
                            value: null,
                            checked: notes.labelFilter == null,
                            child: const Text('All labels'),
                          ),
                          ...notes.availableLabels.map(
                            (label) => CheckedPopupMenuItem<String?>(
                              value: label,
                              checked: notes.labelFilter == label,
                              child: Text(label),
                            ),
                          ),
                        ],
                        child: _FilterChip(
                          label: notes.labelFilter ?? 'Labels',
                          isSelected: notes.labelFilter != null,
                          onTap: () {},
                          color: colorScheme.tertiary,
                        ),
                      ),
                    ],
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
                        ? 'No results found'
                        : notes.view == NotesView.archive
                            ? 'Archive is empty'
                            : notes.view == NotesView.trash
                                ? 'Trash is empty'
                                : notes.filter == NotesFilter.favorites
                                    ? 'No favorites yet'
                                    : 'Your nest is empty',
                    subtitle: _isSearchActive
                        ? 'Try searching for a different keyword.'
                        : notes.view == NotesView.archive
                            ? 'Archived notes will appear here.'
                            : notes.view == NotesView.trash
                                ? 'Deleted notes can be restored from here.'
                                : notes.filter == NotesFilter.favorites
                                    ? 'Long press a note to add it to your favorites.'
                                    : 'Tap the + button to create a new note.',
                    icon: _isSearchActive
                        ? Icons.search_off_rounded
                        : notes.view == NotesView.archive
                            ? Icons.archive_outlined
                            : notes.view == NotesView.trash
                                ? Icons.delete_outline_rounded
                                : notes.filter == NotesFilter.favorites
                                    ? Icons.favorite_border_rounded
                                    : Icons.note_alt_outlined,
                  );
                }

                return ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final note = list[index];
                    return NoteCard(
                      note: note,
                      onTap: () {
                        Navigator.of(context)
                            .push(
                          PageRouteBuilder(
                            pageBuilder: (_, __, ___) =>
                                NoteDetailScreen(note: note),
                            transitionsBuilder: (_, animation, __, child) =>
                                FadeTransition(
                                    opacity: animation, child: child),
                            transitionDuration:
                                const Duration(milliseconds: 300),
                          ),
                        )
                            .then((_) {
                          if (!context.mounted) return;
                          // Refresh notes list when coming back
                          context.read<NotesProvider>().loadNotes();
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: context.watch<NotesProvider>().view ==
              NotesView.notes
          ? RotationTransition(
              turns: _fabRotation,
              child: FloatingActionButton(
                heroTag: 'addNote',
                onPressed: () {
                  final notesProvider = context.read<NotesProvider>();
                  _fabController
                      .forward()
                      .then((_) => _fabController.reverse());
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
            )
          : null,
    );
  }

  IconData _themeIcon(AppThemePreference preference) {
    switch (preference) {
      case AppThemePreference.system:
        return Icons.phone_android_rounded;
      case AppThemePreference.light:
        return Icons.light_mode_rounded;
      case AppThemePreference.dark:
        return Icons.dark_mode_rounded;
    }
  }

  String _viewTitle(NotesView view) => switch (view) {
        NotesView.notes => 'Note Nest',
        NotesView.archive => 'Archive',
        NotesView.trash => 'Trash',
      };

  IconData _viewIcon(NotesView view) => switch (view) {
        NotesView.notes => Icons.notes_rounded,
        NotesView.archive => Icons.archive_outlined,
        NotesView.trash => Icons.delete_outline_rounded,
      };

  CheckedPopupMenuItem<NotesView> _viewMenuItem(
    NotesView value,
    NotesView selectedView,
    IconData icon,
    String label,
  ) =>
      CheckedPopupMenuItem(
        value: value,
        checked: value == selectedView,
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 12),
            Text(label),
          ],
        ),
      );

  PopupMenuItem<AppThemePreference> _themeMenuItem({
    required AppThemePreference preference,
    required AppThemePreference selectedPreference,
    required IconData icon,
    required String label,
  }) {
    final isSelected = preference == selectedPreference;

    return PopupMenuItem<AppThemePreference>(
      value: preference,
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          if (isSelected) const Icon(Icons.check_rounded, size: 20),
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
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.15)
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? color.withOpacity(0.5)
                : theme.colorScheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: isSelected ? color : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
