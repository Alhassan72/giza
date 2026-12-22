import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../utils/app_theme.dart';
import '../utils/evidence_helper.dart';

class EvidenceField extends StatefulWidget {
  final String rawValue;
  final ValueChanged<String> onChanged;
  final String hintText;
  final bool allowDocuments;
  final int minLines;
  final bool readOnly;

  const EvidenceField({
    super.key,
    required this.rawValue,
    required this.onChanged,
    this.hintText = 'أدخل الدليل المادي أو أرفق صور / ملفات PDF...',
    this.allowDocuments = false,
    this.minLines = 1,
    this.readOnly = false,
  });

  @override
  State<EvidenceField> createState() => _EvidenceFieldState();
}

class _EvidenceFieldState extends State<EvidenceField> {
  late final TextEditingController _textCtrl;
  List<String> _files = [];

  @override
  void initState() {
    super.initState();
    final parsed = EvidenceHelper.parse(widget.rawValue);
    _textCtrl = TextEditingController(text: parsed.text);
    _files = List<String>.from(parsed.files);
  }

  @override
  void didUpdateWidget(covariant EvidenceField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rawValue != widget.rawValue) {
      final parsed = EvidenceHelper.parse(widget.rawValue);
      if (_textCtrl.text != parsed.text) {
        _textCtrl.text = parsed.text;
      }
      if (_files.join('|') != parsed.files.join('|')) {
        _files = List<String>.from(parsed.files);
      }
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  void _emit() {
    widget.onChanged(
      EvidenceHelper.encode(text: _textCtrl.text, files: _files),
    );
  }

  Future<void> _pickFiles() async {
    final extensions = widget.allowDocuments
        ? ['png', 'jpg', 'jpeg', 'webp', 'pdf', 'doc', 'docx']
        : ['png', 'jpg', 'jpeg', 'webp', 'pdf'];
    final label = widget.allowDocuments
        ? 'صور أو مستندات (PDF / Word)'
        : 'صور أو ملفات PDF';

    final picked = await openFiles(
      acceptedTypeGroups: [XTypeGroup(label: label, extensions: extensions)],
    );
    if (picked.isEmpty) return;

    final added = <String>[];
    for (final file in picked) {
      added.add(await EvidenceHelper.copyAttachment(file.path));
    }
    if (!mounted) return;
    setState(() => _files = [..._files, ...added]);
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _textCtrl,
                readOnly: widget.readOnly,
                minLines: widget.minLines,
                maxLines: null,
                onChanged: (_) => _emit(),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                ),
              ),
            ),
            if (!widget.readOnly) ...[
              const SizedBox(width: 4),
              IconButton(
                onPressed: _pickFiles,
                tooltip: widget.allowDocuments
                    ? 'إرفاق صور أو مستندات (PDF / Word)'
                    : 'إرفاق صور أو ملفات PDF',
                icon: const Icon(
                  Icons.attach_file,
                  size: 19,
                  color: AppColors.primaryMaroon,
                ),
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
              ),
            ],
          ],
        ),
        if (_files.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int i = 0; i < _files.length; i++)
                _AttachmentChip(
                  filePath: _files[i],
                  readOnly: widget.readOnly,
                  onOpen: () =>
                      EvidenceHelper.openAttachment(context, _files[i]),
                  onRemove: () {
                    setState(() => _files.removeAt(i));
                    _emit();
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _AttachmentChip extends StatelessWidget {
  final String filePath;
  final bool readOnly;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  const _AttachmentChip({
    required this.filePath,
    required this.readOnly,
    required this.onOpen,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isImg = EvidenceHelper.isImagePath(filePath);
    final isPdf = EvidenceHelper.isPdfPath(filePath);
    final name = EvidenceHelper.fileNameFor(filePath);

    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryMaroonLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primaryMaroon.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isImg
                ? Icons.image_outlined
                : isPdf
                ? Icons.picture_as_pdf_outlined
                : Icons.description_outlined,
            size: 16,
            color: AppColors.primaryMaroon,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: InkWell(
              onTap: onOpen,
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryMaroon,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          if (!readOnly) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(
                  Icons.close,
                  size: 15,
                  color: AppColors.dangerRed,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
