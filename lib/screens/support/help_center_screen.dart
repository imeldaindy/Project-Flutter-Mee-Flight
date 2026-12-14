import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/help_center.dart';
import '../../widgets/main_button.dart';
import 'complaint_form_screen.dart';

class HelpCenterScreen extends StatefulWidget {
  /// Di tab Bantuan tidak ada tombol kembali. Isi true kalau layar ini
  /// dibuka dengan Navigator.push dari tempat lain.
  final bool showBackButton;

  const HelpCenterScreen({super.key, this.showBackButton = false});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final searchController = TextEditingController();
  String query = '';

  // Indeks FAQ yang sedang terbuka (null = semua tertutup).
  int? expanded;

  // Jawaban "Apakah ini membantu?" per FAQ: true = Ya, false = Tidak.
  final Map<int, bool> feedback = {};

  String? _ticketsError;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTickets() async {
    try {
      await loadComplaintTickets();

      if (!mounted) return;
      setState(() => _ticketsError = null);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _ticketsError = e.message);
    }
  }

  List<int> get _visibleFaqs {
    final q = query.trim().toLowerCase();
    final result = <int>[];

    for (int i = 0; i < faqItems.length; i++) {
      final item = faqItems[i];
      if (q.isEmpty ||
          item.question.toLowerCase().contains(q) ||
          item.answer.toLowerCase().contains(q)) {
        result.add(i);
      }
    }

    return result;
  }

  Future<void> _openComplaintForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ComplaintFormScreen()),
    );

    if (!mounted) return;

    setState(() {});
    _loadTickets();
  }

  @override
  Widget build(BuildContext context) {
    final faqs = _visibleFaqs;
    final searching = query.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: widget.showBackButton ? 0 : 20,
        leading: widget.showBackButton
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                color: Colors.black,
              )
            : null,
        title: const Text(
          'Bantuan',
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: searchController,
                      onChanged: (value) => setState(() => query = value),
                      decoration: InputDecoration(
                        hintText: 'Cari pertanyaan....',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        suffixIcon: searching
                            ? IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: () {
                                  searchController.clear();
                                  setState(() => query = '');
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFBDBDBD),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: blue),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Pertanyaan Umum',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (faqs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Pertanyaan tidak ditemukan.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else
                      for (final i in faqs) ...[
                        _FaqCard(
                          item: faqItems[i],
                          open: expanded == i,
                          answer: feedback[i],
                          onToggle: () {
                            setState(() {
                              expanded = expanded == i ? null : i;
                            });
                          },
                          onAnswer: (value) {
                            setState(() => feedback[i] = value);
                          },
                        ),
                        const SizedBox(height: 14),
                      ],
                    if (!searching &&
                        (complaintTickets.isNotEmpty ||
                            _ticketsError != null)) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Tiket Keluhan',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (complaintTickets.isEmpty && _ticketsError != null)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _ticketsError!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFD32F2F),
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _loadTickets,
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      for (final ticket in complaintTickets) ...[
                        _TicketCard(ticket: ticket),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: MainButton(
                text: 'Ajukan Pertanyaan / Keluhan',
                onPressed: _openComplaintForm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const List<BoxShadow> _cardShadow = [
  BoxShadow(
    color: Color(0x1A0B2E5C),
    blurRadius: 8,
    offset: Offset(0, 3),
  ),
];

class _FaqCard extends StatelessWidget {
  final FaqItem item;
  final bool open;
  final bool? answer;
  final VoidCallback onToggle;
  final ValueChanged<bool> onAnswer;

  const _FaqCard({
    required this.item,
    required this.open,
    required this.answer,
    required this.onToggle,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6EBF2)),
        boxShadow: _cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.question,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                  ),
                  Icon(
                    open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.answer,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
                        'Apakah ini membantu?',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _AnswerChip(
                        label: 'Ya',
                        selected: answer == true,
                        onTap: () => onAnswer(true),
                      ),
                      const SizedBox(width: 10),
                      _AnswerChip(
                        label: 'Tidak',
                        selected: answer == false,
                        onTap: () => onAnswer(false),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AnswerChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AnswerChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFDDEBFF) : Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? blue : const Color(0xFFBFD3EE),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: navy),
          ),
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final ComplaintTicket ticket;

  const _TicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    final processing = ticket.status == ComplaintStatus.processing;
    final files = ticket.attachments.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6EBF2)),
        boxShadow: _cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${ticket.code} ${ticket.title}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  files > 0
                      ? 'Dikirim ${ticket.dateLabel} · $files lampiran'
                      : 'Dikirim ${ticket.dateLabel}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: processing
                  ? const Color(0xFFFFD3A8)
                  : const Color(0xFF8FF0BE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              processing ? 'Diproses' : 'Selesai',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}