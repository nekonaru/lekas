import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/backup_crypto.dart';
import 'package:lekas/data/backup_service.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/task_repository.dart';

/// The import used to hand raw JSON maps straight to drift, which threw on
/// the first row after every table had already been emptied. These tests
/// pin the ordering down: check, then write, and never in between.
void main() {
  late AppDatabase db;
  late BackupService backup;
  late TaskRepository tasks;
  late Directory temp;

  final now = DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> spaceJson({String id = 'sp1', String name = 'Basis Data'}) => {
        'id': id,
        'name': name,
        'code': 'BD',
        'color': 42,
        'kind': 'course',
        'archived': false,
        'createdAt': now,
        'updatedAt': now,
      };

  Map<String, dynamic> taskJson({String id = 't1', String title = 'Laprak'}) => {
        'id': id,
        'spaceId': 'sp1',
        'title': title,
        'priority': 1,
        'status': 'todo',
        'isGroup': false,
        'pinned': false,
        'inbox': false,
        'createdAt': now,
        'updatedAt': now,
      };

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    backup = BackupService(db);
    tasks = TaskRepository(db);
    temp = Directory.systemTemp.createTempSync('lekas_backup_test');
  });

  tearDown(() async {
    await db.close();
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  Future<File> writeBackup(Object payload) async {
    final file = File('${temp.path}/backup.json');
    await file.writeAsString(payload is String ? payload : jsonEncode(payload));
    return file;
  }

  group('encrypted backups', () {
    test('the wrong password is refused before anything is written', () async {
      final file = File('${temp.path}/wrong.lekas');
      final sealed = BackupCrypto.encrypt(
        plain: utf8.encode('{"version":"1.0"}'),
        password: 'benar',
      );
      await file.writeAsBytes(sealed);
      await expectLater(
        backup.importEncryptedFromJson(file, password: 'salah'),
        throwsA(isA<BackupPasswordException>()),
      );
    });
  });

  group('automatic backup rotation', () {
    test('copies into the folder and keeps the newest five', () async {
      final source = File('${temp.path}/source.json');
      await source.writeAsString('{"version":"1.0"}');
      final folder = Directory('${temp.path}/auto')..createSync();

      // Six dated copies already there, oldest last by name.
      for (var i = 0; i < 6; i++) {
        await File('${folder.path}/lekas_backup_2020-01-0$i.json')
            .writeAsString('{}');
      }
      await backup.copyBackupTo(source, folder.path, keep: 5);

      final names = folder
          .listSync()
          .whereType<File>()
          .map((file) => file.path.split(RegExp(r'[\\/]')).last)
          .toList();
      expect(names, hasLength(5));
      // The oldest dated one was rotated out.
      expect(names.contains('lekas_backup_2020-01-00.json'), isFalse);
    });

    test('nothing runs without a folder, and once a day with one', () async {
      expect(await backup.autoBackupIfDue(), isNull);

      final folder = Directory('${temp.path}/auto')..createSync();
      await db.into(db.settings).insert(Setting(
            key: BackupService.autoBackupFolderKey,
            value: folder.path,
          ));
      final now = DateTime.now();
      await db.into(db.settings).insert(Setting(
            key: 'last_backup_at',
            value: '${now.millisecondsSinceEpoch}',
          ));
      // A backup from a minute ago is not due again.
      expect(await backup.autoBackupIfDue(now: now), isNull);
      // A day later it is, and one copy lands in the folder. The export is
      // injected because the real one writes to the app documents folder.
      final later = now.add(const Duration(days: 1, minutes: 1));
      final written = await backup.autoBackupIfDue(
        now: later,
        export: () async {
          final file = File('${temp.path}/export.json');
          await file.writeAsString('{"version":"1.0"}');
          return file;
        },
      );
      expect(written, isNotNull);
      expect(folder.listSync().whereType<File>(), hasLength(1));
    });
  });

  group('import checks before it writes', () {
    test('a backup without a version is refused', () async {
      final file = await writeBackup({'spaces': []});

      await expectLater(
        backup.importFromJson(file, mode: 'replace'),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('a backup that is not a JSON object is refused', () async {
      final file = await writeBackup('[1, 2, 3]');

      await expectLater(
        backup.importFromJson(file),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('a broken JSON file is refused', () async {
      final file = await writeBackup('{not json');

      await expectLater(
        backup.importFromJson(file),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('a table holding something other than rows is refused', () async {
      final file = await writeBackup({'version': '1.0', 'tasks': 'oops'});

      await expectLater(
        backup.importFromJson(file),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('a row with a broken field leaves the current data alone', () async {
      await tasks.insertTask(Task(
        id: 'keep',
        title: 'Tugas lama',
        priority: 1,
        status: 'todo',
        isGroup: false,
        pinned: false,
        inbox: false,
        createdAt: now,
        updatedAt: now,
      ));

      final file = await writeBackup({
        'version': '1.0',
        'tasks': [
          taskJson(id: 'new'),
          {'id': 'broken', 'title': 12},
        ],
      });

      await expectLater(
        backup.importFromJson(file, mode: 'replace'),
        throwsA(isA<BackupFormatException>()),
      );

      final kept = await db.select(db.tasks).get();
      expect(kept, hasLength(1));
      expect(kept.single.id, 'keep');
    });

    test('a file over the size limit is refused before it is read', () async {
      final file = File('${temp.path}/huge.json');
      final filler = ' ' * (1024 * 1024);
      for (var i = 0; i <= BackupService.maxBackupBytes ~/ (1024 * 1024); i++) {
        await file.writeAsString(filler, mode: FileMode.append);
      }

      await expectLater(
        backup.importFromJson(file, mode: 'replace'),
        throwsA(isA<BackupFormatException>()),
      );
    });
  });

  group('import writes real rows', () {
    test('replace mode swaps the data and keeps every field', () async {
      await tasks.insertTask(Task(
        id: 'old',
        title: 'Tugas lama',
        priority: 1,
        status: 'todo',
        isGroup: false,
        pinned: false,
        inbox: false,
        createdAt: now,
        updatedAt: now,
      ));

      final file = await writeBackup({
        'version': '1.0',
        'spaces': [spaceJson()],
        'tasks': [taskJson()],
      });

      final stats = await backup.importFromJson(file, mode: 'replace');

      expect(stats['spaces'], 1);
      expect(stats['tasks'], 1);

      final space = await (db.select(db.spaces)
            ..where((t) => t.id.equals('sp1')))
          .getSingle();
      expect(space.name, 'Basis Data');
      expect(space.code, 'BD');
      expect(space.color, 42);
      expect(space.kind, 'course');
      expect(space.archived, isFalse);

      final rows = await db.select(db.tasks).get();
      expect(rows, hasLength(1));
      expect(rows.single.title, 'Laprak');
      expect(rows.single.spaceId, 'sp1');
    });

    test('merge mode keeps rows that are not in the file', () async {
      await tasks.insertTask(Task(
        id: 'keep',
        title: 'Tugas lama',
        priority: 1,
        status: 'todo',
        isGroup: false,
        pinned: false,
        inbox: false,
        createdAt: now,
        updatedAt: now,
      ));

      final file = await writeBackup({
        'version': '1.0',
        'tasks': [taskJson()],
      });
      await backup.importFromJson(file, mode: 'merge');

      final rows = await (db.select(db.tasks)
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();
      expect(rows.map((t) => t.id), ['keep', 't1']);
    });

    test('a table left out of the file reports no rows', () async {
      final file = await writeBackup({'version': '1.0'});

      final stats = await backup.importFromJson(file, mode: 'merge');

      expect(stats.containsKey('tasks'), isFalse);
    });
  });

  group('import refuses attachment rows a backup cannot honestly carry', () {
    Map<String, dynamic> attachmentJson({
      String id = 'a1',
      String kind = 'file',
      String pathOrUrl = '/storage/emulated/0/Download/laprak.pdf',
    }) =>
        {
          'id': id,
          'taskId': 't1',
          'kind': kind,
          'pathOrUrl': pathOrUrl,
          'createdAt': now,
        };

    test('a file row pointing into app private storage is dropped', () async {
      final file = await writeBackup({
        'version': '1.0',
        'tasks': [taskJson()],
        'attachments': [
          attachmentJson(),
          attachmentJson(
            id: 'evil',
            pathOrUrl: '/data/user/0/com.lekas.lekas/databases/lekas.sqlite',
          ),
        ],
      });

      final stats = await backup.importFromJson(file, mode: 'merge');

      // The hostile row never reaches the table the share sheet reads.
      expect(stats['attachments'], 1);
      final rows = await db.select(db.attachments).get();
      expect(rows.map((row) => row.id), ['a1']);
    });

    test('a link row with a non http scheme is dropped', () async {
      final file = await writeBackup({
        'version': '1.0',
        'attachments': [
          attachmentJson(id: 'ok', kind: 'link', pathOrUrl: 'https://a.com/x'),
          attachmentJson(id: 'bad', kind: 'link', pathOrUrl: 'file:///data/misc/x'),
        ],
      });

      await backup.importFromJson(file, mode: 'merge');

      final rows = await db.select(db.attachments).get();
      expect(rows.map((row) => row.id), ['ok']);
    });
  });
}
