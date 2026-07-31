import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_notes_app/models/note_model.dart';

void main() {
  test('Note copyWith preserves labels', () {
    final note = Note(
      id: '1',
      title: 'Plan',
      description: 'Release checklist',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      labels: const ['Work', 'Important'],
    );

    final updated = note.copyWith(title: 'Updated plan');

    expect(updated.title, 'Updated plan');
    expect(updated.labels, ['Work', 'Important']);
  });

  test('Note copyWith updates archive and trash state', () {
    final note = Note(
      id: '1',
      title: 'Plan',
      description: '',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    final archived = note.copyWith(isArchived: true);
    final trashed = archived.copyWith(isArchived: false, isTrashed: true);

    expect(archived.isArchived, isTrue);
    expect(trashed.isArchived, isFalse);
    expect(trashed.isTrashed, isTrue);
  });
}
