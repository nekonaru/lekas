import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../core/constants.dart';
import '../../data/providers.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';

class AttachmentScreen extends ConsumerStatefulWidget {
  final String taskId;
  const AttachmentScreen({super.key, required this.taskId});

  @override
  ConsumerState<AttachmentScreen> createState() => _AttachmentScreenState();
}

class _AttachmentScreenState extends ConsumerState<AttachmentScreen> {
  late Future<List<Attachment>> _attachments;

  @override
  void initState() {
    super.initState();
    _attachments = _load();
  }

  Future<List<Attachment>> _load() =>
      ref.read(attachmentRepositoryProvider).getAttachments(widget.taskId);

  /// Sends the attachment to another app (design section 7.6).
  Future<void> _share(Attachment attachment) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      if (attachment.kind == 'link') {
        await SharePlus.instance.share(ShareParams(text: attachment.pathOrUrl));
        return;
      }
      final file = File(attachment.pathOrUrl);
      if (!await file.exists()) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.attachmentFileMissing)),
        );
        return;
      }
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (_) {
      // A share sheet can fail when no app accepts the payload.
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.attachmentFileMissing)),
      );
    }
  }

  static const Set<String> _imageExtensions = {
    'png',
    'jpg',
    'jpeg',
    'gif',
    'webp',
    'bmp',
  };

  /// A small thumbnail for images, an icon for everything else. The mime
  /// column stores the extension here, so both are checked.
  Widget _preview(Attachment attachment) {
    final mime = (attachment.mime ?? '').toLowerCase();
    final name = attachment.pathOrUrl.split('.').last.toLowerCase();
    final isImage = mime.startsWith('image/') || _imageExtensions.contains(name);
    if (!isImage) {
      return const Icon(Icons.insert_drive_file_outlined);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        File(attachment.pathOrUrl),
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        // A thumbnail does not need the full photo in memory.
        cacheWidth: 132,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.image_not_supported_outlined),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.attachmentsTitle)),
      body: FutureBuilder<List<Attachment>>(
        future: _attachments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final attachments = snapshot.data ?? [];

          return ListView.builder(
            itemCount: attachments.length,
            itemBuilder: (context, index) {
              final attachment = attachments[index];
              return ListTile(
                leading: _preview(attachment),
                title: Text(attachment.pathOrUrl.split('/').last),
                subtitle: Text(attachment.kind),
                trailing: const Icon(Icons.share),
                onTap: () => _share(attachment),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final repo = ref.read(attachmentRepositoryProvider);
          final result = await FilePicker.platform.pickFiles(
            type: FileType.any,
          );
          if (result != null && result.files.single.path != null) {
            final file = File(result.files.single.path!);
            final size = await file.length();
            // Keeps a huge file from being copied into the app directory
            // without the user ever seeing why the app grew.
            if (size > maxAttachmentBytes) {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    l10n.attachmentTooBig(maxAttachmentBytes ~/ (1024 * 1024)),
                  ),
                ),
              );
              return;
            }
            // Copy into app-owned storage so moving or deleting the picked
            // file (or restoring a backup on another device) never leaves
            // a dead path behind.
            final id = const Uuid().v4();
            final dir = Directory(
                '${(await getApplicationDocumentsDirectory()).path}/lekas_attachments');
            await dir.create(recursive: true);
            final safeName = result.files.single.name
                .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
            final stored = await file.copy('${dir.path}/${id}_$safeName');
            await repo.insertAttachment(Attachment(
              id: id,
              taskId: widget.taskId,
              kind: 'file',
              pathOrUrl: stored.path,
              mime: result.files.single.extension,
              sizeBytes: size,
              createdAt: DateTime.now().millisecondsSinceEpoch,
            ));
            if (mounted) setState(() => _attachments = _load());
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
