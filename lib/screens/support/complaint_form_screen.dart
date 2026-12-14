import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/help_center.dart';
import '../../widgets/main_button.dart';
import '../../widgets/register_field.dart';

const int _maxAttachments = 3;
const int _maxAttachmentBytes = 5 * 1024 * 1024; // 5 MB

class ComplaintFormScreen extends StatefulWidget {
  const ComplaintFormScreen({super.key});

  @override
  State<ComplaintFormScreen> createState() => _ComplaintFormScreenState();
}

class _ComplaintFormScreenState extends State<ComplaintFormScreen> {
  final _formKey = GlobalKey<FormState>();

  String category = complaintCategories.first;

  final bookingController = TextEditingController();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  final List<ComplaintAttachment> attachments = [];

  bool _sending = false;

  @override
  void dispose() {
    bookingController.dispose();
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: blue),
      ),
    );
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickFiles() async {
    if (attachments.length >= _maxAttachments) {
      _showMessage('Maksimal $_maxAttachments lampiran.');
      return;
    }

    FilePickerResult? result;

    try {
      result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
        withData: true,
      );
    } catch (_) {
      if (mounted) _showMessage('Tidak bisa membuka pemilih file.');
      return;
    }

    if (result == null || !mounted) return;

    bool tooBig = false;
    bool tooMany = false;

    for (final file in result.files) {
      if (attachments.length >= _maxAttachments) {
        tooMany = true;
        break;
      }

      final bytes = file.bytes;
      if (bytes == null) continue;

      if (bytes.length > _maxAttachmentBytes) {
        tooBig = true;
        continue;
      }

      attachments.add(ComplaintAttachment(name: file.name, bytes: bytes));
    }

    setState(() {});

    if (tooBig) {
      _showMessage('File lebih dari 5 MB tidak ditambahkan.');
    } else if (tooMany) {
      _showMessage('Maksimal $_maxAttachments lampiran.');
    }
  }

  void _removeAttachment(int index) {
    setState(() {
      attachments.removeAt(index);
    });
  }

  Future<void> _send() async {
    if (_sending) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _sending = true);

    try {
      await submitComplaintTicket(
        category: category,
        title: titleController.text.trim(),
        bookingCode: bookingController.text.trim(),
        description: descriptionController.text.trim(),
        attachments: attachments,
      );

      if (!mounted) return;

      _showMessage('Keluhan terkirim.');

      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
          color: Colors.black,
        ),
        title: const Text(
          'Ajukan Keluhan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kategori',
                        style: TextStyle(
                          fontSize: 14,
                          color: navy,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 9),
                      DropdownButtonFormField<String>(
                        value: category,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down),
                        decoration: _decoration(''),
                        style: const TextStyle(fontSize: 14, color: navy),
                        items: [
                          for (final item in complaintCategories)
                            DropdownMenuItem(value: item, child: Text(item)),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => category = value);
                        },
                      ),
                      const SizedBox(height: 22),
                      RegisterField(
                        label: 'Nomor Booking (opsional)',
                        hint: 'Contoh: MF7K24',
                        controller: bookingController,
                      ),
                      const SizedBox(height: 22),
                      RegisterField(
                        label: 'Judul',
                        hint: 'Ringkas masalahmu',
                        controller: titleController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Judul wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Deskripsi',
                        style: TextStyle(
                          fontSize: 14,
                          color: navy,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 9),
                      TextFormField(
                        controller: descriptionController,
                        minLines: 8,
                        maxLines: 8,
                        decoration: _decoration(
                          'Ceritakan kendalamu atau keluhanmu',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Deskripsi wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 28),
                      _DashedButton(
                        text: '+ Tambahkan Lampiran',
                        onTap: _pickFiles,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Maksimal $_maxAttachments file, 5 MB per file '
                        '(JPG, PNG, atau PDF).',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      if (attachments.isNotEmpty) const SizedBox(height: 14),
                      for (int i = 0; i < attachments.length; i++) ...[
                        _AttachmentTile(
                          attachment: attachments[i],
                          onRemove: () => _removeAttachment(i),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: MainButton(
                text: _sending ? 'Mengirim...' : 'Kirim Permintaan',
                onPressed: _send,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _sizeText(int bytes) {
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).ceil()} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

class _AttachmentTile extends StatelessWidget {
  final ComplaintAttachment attachment;
  final VoidCallback onRemove;

  const _AttachmentTile({
    required this.attachment,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE6EBF2)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 48,
              height: 48,
              child: attachment.isImage
                  ? Image.memory(
                      attachment.bytes,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const _FileIcon(),
                    )
                  : const _FileIcon(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _sizeText(attachment.sizeBytes),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Hapus lampiran',
            icon: const Icon(Icons.close, size: 20),
            color: const Color(0xFF64748B),
          ),
        ],
      ),
    );
  }
}

class _FileIcon extends StatelessWidget {
  const _FileIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE0ECFB),
      child: const Icon(
        Icons.insert_drive_file_outlined,
        color: blue,
        size: 26,
      ),
    );
  }
}

class _DashedButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _DashedButton({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedBorderPainter(color: blue, radius: 16),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            height: 60,
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  color: blue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    const dash = 2.5;
    const gap = 2.5;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dash),
          paint,
        );
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}