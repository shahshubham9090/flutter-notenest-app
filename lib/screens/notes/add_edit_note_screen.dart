import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/note_model.dart';
import '../../providers/notes_provider.dart';
import '../../theme/app_theme.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  int _selectedColorIndex = 0;
  bool _isFavorite = false;
  bool _isPinned = false;
  late List<String> _labels;
  bool _isSaving = false;

  bool get isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _descController =
        TextEditingController(text: widget.note?.description ?? '');
    _selectedColorIndex = widget.note?.colorIndex ?? 0;
    _isFavorite = widget.note?.isFavorite ?? false;
    _isPinned = widget.note?.isPinned ?? false;
    _labels = List.of(widget.note?.labels ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title cannot be empty')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final notesProvider = context.read<NotesProvider>();

    if (isEditing) {
      await notesProvider.updateNote(
        note: widget.note!,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        colorIndex: _selectedColorIndex,
        isFavorite: _isFavorite,
        isPinned: _isPinned,
        labels: _labels,
      );
    } else {
      await notesProvider.addNote(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        colorIndex: _selectedColorIndex,
        isFavorite: _isFavorite,
        isPinned: _isPinned,
        labels: _labels,
      );
    }

    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorList =
        isDark ? AppTheme.noteColorsDark : AppTheme.noteColorsLight;
    // Fallback if index is somehow out of bounds
    final bgColor = _selectedColorIndex < colorList.length
        ? colorList[_selectedColorIndex]
        : theme.colorScheme.surface;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color: _isPinned
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
            ),
            onPressed:
                _isSaving ? null : () => setState(() => _isPinned = !_isPinned),
            tooltip: _isPinned ? 'Unpin note' : 'Pin note',
          ),
          IconButton(
            icon: Icon(
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color:
                  _isFavorite ? Colors.redAccent : theme.colorScheme.onSurface,
            ),
            onPressed: _isSaving
                ? null
                : () => setState(() => _isFavorite = !_isFavorite),
            tooltip: _isFavorite ? 'Remove favorite' : 'Add favorite',
          ),
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                  child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))),
            )
          else
            TextButton(
              onPressed: _save,
              child: Text(
                'Save',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _titleController,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Title',
                          hintStyle: theme.textTheme.headlineMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant
                                .withOpacity(0.5),
                            fontWeight: FontWeight.w600,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          filled: false,
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _NoteStatusChip(
                            label: 'Pinned',
                            icon: Icons.push_pin_rounded,
                            isSelected: _isPinned,
                            selectedColor: theme.colorScheme.primary,
                            onTap: () => setState(() => _isPinned = !_isPinned),
                          ),
                          _NoteStatusChip(
                            label: 'Favorite',
                            icon: Icons.favorite_rounded,
                            isSelected: _isFavorite,
                            selectedColor: Colors.redAccent,
                            onTap: () =>
                                setState(() => _isFavorite = !_isFavorite),
                          ),
                          _NoteStatusChip(
                            label: 'Add label',
                            icon: Icons.label_outline_rounded,
                            isSelected: false,
                            selectedColor: theme.colorScheme.primary,
                            onTap: _addLabel,
                          ),
                        ],
                      ),
                      if (_labels.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _labels
                              .map((label) => InputChip(
                                    label: Text(label),
                                    onDeleted: () =>
                                        setState(() => _labels.remove(label)),
                                  ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descController,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.6,
                          color: theme.colorScheme.onSurface.withOpacity(0.85),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Note',
                          hintStyle: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant
                                .withOpacity(0.5),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          filled: false,
                        ),
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                      ),
                      const SizedBox(height: 60), // padding at bottom
                    ],
                  ),
                ),
              ),
              // Bottom color picker bar
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: theme.colorScheme.outlineVariant.withOpacity(0.3),
                    ),
                  ),
                ),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: colorList.length,
                  itemBuilder: (context, index) {
                    final color = colorList[index];
                    final isSelected = _selectedColorIndex == index;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColorIndex = index),
                      child: Container(
                        margin: const EdgeInsets.only(
                            right: 12, top: 12, bottom: 12),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant
                                    .withOpacity(0.5),
                            width: isSelected ? 2.5 : 1,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: ThemeData.estimateBrightnessForColor(
                                            color) ==
                                        Brightness.dark
                                    ? Colors.white
                                    : Colors.black87,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addLabel() async {
    final controller = TextEditingController();
    final label = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add label'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Work'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Add')),
        ],
      ),
    );
    controller.dispose();
    final normalized = label?.trim();
    if (normalized == null || normalized.isEmpty) return;
    if (_labels.any((item) => item.toLowerCase() == normalized.toLowerCase())) {
      return;
    }
    setState(() => _labels.add(normalized));
  }
}

class _NoteStatusChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _NoteStatusChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor =
        isSelected ? selectedColor : theme.colorScheme.outlineVariant;
    final contentColor =
        isSelected ? selectedColor : theme.colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? selectedColor.withOpacity(0.12)
              : theme.colorScheme.surface.withOpacity(0.48),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor.withOpacity(0.7)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: contentColor),
            const SizedBox(width: 7),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: contentColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
