import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/pricing.dart';

class BaggageInformationScreen extends StatelessWidget {
  const BaggageInformationScreen({super.key});

  static const List<String> _prohibitedItems = [
    'Benda tajam di bagasi kabin',
    'Cairan lebih dari 100 ml di kabin',
    'Bahan mudah terbakar dan bertekanan',
    'Power bank di bagasi tercatat',
  ];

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
          'Informasi Bagasi',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Row(
              children: [
                Expanded(
                  child: _WeightCard(
                    label: 'Bagasi Kabin',
                    value: '7 kg',
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: _WeightCard(
                    label: 'Bagasi Tercatat',
                    value: '20 kg',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              decoration: _cardDecoration(),
              child: Column(
                children: [
                  const _InfoRow(
                    label: 'Ukuran maks. Kabin',
                    value: '56 × 36 × 23 cm',
                  ),
                  const SizedBox(height: 18),
                  const _InfoRow(
                    label: 'Jumlah bagasi kabin',
                    value: '1 buah',
                  ),
                  const SizedBox(height: 18),
                  _InfoRow(
                    label: 'Biaya tambahan',
                    value: '${formatRupiah(baggagePricePerKg)} / kg',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Barang yang dilarang',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final item in _prohibitedItems)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 8,
                        bottom: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: orange,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              item,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Tambah bagasi bisa dilakukan saat Online Check-in.',
                style: TextStyle(
                  fontSize: 13,
                  color: navy,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE6EBF2)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A0B2E5C),
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    );
  }
}

class _WeightCard extends StatelessWidget {
  final String label;
  final String value;

  const _WeightCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
      decoration: BaggageInformationScreen._cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ],
    );
  }
}