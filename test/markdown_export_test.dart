import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/domain/markdown_export.dart';

void main() {
  Task task(String id, {String status = 'todo', String? notes, int? deadline, String? spaceId}) =>
      Task(
        id: id,
        spaceId: spaceId,
        title: 'Task $id',
        notes: notes,
        priority: 1,
        status: status,
        isGroup: false,
        pinned: false,
        inbox: false,
        deadline: deadline,
        createdAt: 1,
        updatedAt: 1,
      );

  test('tasks export as a checklist, open first then done', () {
    final md = tasksToMarkdown(
      [
        task('done', status: 'done'),
        task('open', notes: 'bab 1\nbab 2', spaceId: 's1'),
      ],
      spaceNames: {'s1': 'Kalkulus'},
    );
    expect(md.indexOf('Task open'), lessThan(md.indexOf('Task done')));
    expect(md, contains('- [ ] Task open'));
    expect(md, contains('- [x] Task done'));
    expect(md, contains('  - Kalkulus'));
    expect(md, contains('  > bab 1\n  > bab 2'));
    expect(md, contains('## Done'));
  });

  test('a checklist reads back into tasks', () {
    const content = '# Catatan\n'
        'Teks biasa yang bukan tugas.\n'
        '- [ ] Beli buku\n'
        '  - [x] Sudah dicicil\n'
        '* [X] Kirim laporan\n'
        '+ [ ]  \n'
        '- bukan checklist\n';
    final rows = parseTaskMarkdown(content);
    expect(rows.map((row) => row.title), ['Beli buku', 'Sudah dicicil', 'Kirim laporan']);
    expect(rows.map((row) => row.done), [false, true, true]);
  });

  test('an exported checklist imports back to the same titles', () {
    final exported = tasksToMarkdown([task('a'), task('b', status: 'done')]);
    final rows = parseTaskMarkdown(exported);
    expect(rows.map((row) => row.title), ['Task a', 'Task b']);
    expect(rows.last.done, isTrue);
  });

  test('cards export front, answer and deck', () {
    final md = cardsToMarkdown(
      [
        FlashCard(
          id: 'c1',
          spaceId: 's1',
          front: 'Fotosintesis?',
          back: 'Di kloroplas',
          dueAt: 0,
          intervalDays: 0,
          easeFactor: 2.5,
          repetitions: 0,
          lapses: 0,
          kind: 'qa',
          sortOrder: 0,
          createdAt: 1,
          updatedAt: 1,
        ),
      ],
      spaceNames: {'s1': 'Biologi'},
    );
    expect(md, contains('## Fotosintesis?'));
    expect(md, contains('Di kloroplas'));
    expect(md, contains('_Biologi_'));
  });
}
