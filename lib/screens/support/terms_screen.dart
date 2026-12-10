import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

class _TermsSection {
  final String title;
  final String body;

  const _TermsSection(this.title, this.body);
}

const List<_TermsSection> _termsSections = [
  _TermsSection(
    '1. Pengguna Aplikasi',
    'Mee-Flight membantu kamu check-in, mengatur bagasi, dan meminta '
        'bantuan bandara. Data yang kamu isi harus sesuai identitas pada '
        'tiket.',
  ),
  _TermsSection(
    '2. Data Pribadi dan Privasi',
    'Data yang kamu berikan, seperti nama, nomor identitas, dan kontak, '
        'dipakai untuk keperluan layanan di Mee-Flight: check-in, '
        'pembayaran, dan bantuan bandara. Jaga kerahasiaan akunmu dan '
        'jangan bagikan kata sandi ke orang lain.',
  ),
  _TermsSection(
    '3. Check-in dan Bagasi',
    'Check-in online mengikuti jadwal yang ditetapkan maskapai. Batas '
        'bagasi gratis dan biaya bagasi tambahan mengikuti kebijakan '
        'maskapai pada tiketmu. Pastikan berat bagasi sesuai sebelum tiba '
        'di bandara.',
  ),
  _TermsSection(
    '4. Pembayaran dan Pengembalian Dana',
    'Pembayaran bagasi tambahan dilakukan lewat metode yang tersedia di '
        'aplikasi, dan bukti pembayaran dapat diunduh. Pengembalian dana '
        'mengikuti kebijakan maskapai dan dapat ditanyakan lewat menu '
        'Bantuan.',
  ),
  _TermsSection(
    '5. Bantuan dan Keluhan',
    'Kamu dapat mengajukan permintaan bantuan khusus dan keluhan lewat '
        'aplikasi. Sertakan kode booking dan penjelasan yang jelas supaya '
        'tim kami bisa menindaklanjuti lebih cepat.',
  ),
];

class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  /// Hanya satu bagian terbuka sekaligus. Awalnya bagian pertama terbuka.
  int? _openIndex = 0;

  void _toggle(int index) {
    setState(() {
      _openIndex = _openIndex == index ? null : index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Syarat dan Ketentuan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          const Text(
            'Dengan memakai Mee-Flight, kamu menyetujui ketentuan berikut.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < _termsSections.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TermsTile(
                section: _termsSections[i],
                expanded: _openIndex == i,
                onTap: () => _toggle(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _TermsTile extends StatelessWidget {
  final _TermsSection section;
  final bool expanded;
  final VoidCallback onTap;

  const _TermsTile({
    required this.section,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6EBF2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0B2E5C),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          section.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                      ),
                      Icon(
                        expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: const Color(0xFF64748B),
                      ),
                    ],
                  ),
                  if (expanded) ...[
                    const SizedBox(height: 12),
                    Text(
                      section.body,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}