import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/domain/energy.dart';

/// The Today suggestion ranks open tasks by how well their energy level fits
/// the time of day, then by the nearest deadline. Missing energy (older rows)
/// is treated as medium. These checks keep that rule stable.
void main() {
  Task task(String id, String energy, {int? deadline}) => Task(
        id: id,
        title: id,
        priority: 1,
        status: 'todo',
        isGroup: false,
        pinned: false,
        inbox: false,
        energy: energy,
        deadline: deadline,
        createdAt: 1,
        updatedAt: 1,
      );

  final morning = DateTime(2026, 11, 30, 8);
  final afternoon = DateTime(2026, 11, 30, 14);
  final evening = DateTime(2026, 11, 30, 19);

  test('the morning prefers heavy work', () {
    final picked = suggestByEnergy(
      [task('light', 'light'), task('heavy', 'heavy')],
      morning,
    );
    expect(picked?.id, 'heavy');
  });

  test('the evening prefers light work', () {
    final picked = suggestByEnergy(
      [task('heavy', 'heavy'), task('light', 'light')],
      evening,
    );
    expect(picked?.id, 'light');
  });

  test('midday prefers medium work', () {
    final picked = suggestByEnergy(
      [task('light', 'light'), task('medium', 'medium')],
      afternoon,
    );
    expect(picked?.id, 'medium');
  });

  test('a missing energy level reads as medium', () {
    final legacy = Task(
      id: 'legacy',
      title: 'legacy',
      priority: 1,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: false,
      createdAt: 1,
      updatedAt: 1,
    );
    final picked = suggestByEnergy([task('light', 'light'), legacy], afternoon);
    expect(picked?.id, 'legacy');
  });

  test('equal energy breaks the tie by nearest deadline', () {
    final picked = suggestByEnergy(
      [
        task('later', 'medium', deadline: 2000),
        task('sooner', 'medium', deadline: 1000),
        task('none', 'medium'),
      ],
      afternoon,
    );
    expect(picked?.id, 'sooner');
  });

  test('done tasks are never suggested', () {
    final done = Task(
      id: 'done',
      title: 'done',
      priority: 1,
      status: 'done',
      isGroup: false,
      pinned: false,
      inbox: false,
      energy: 'medium',
      createdAt: 1,
      updatedAt: 1,
    );
    expect(suggestByEnergy([done], afternoon), isNull);
  });
}
