import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/booking_store.dart';
import '../../models/flight_history.dart';

enum _HistoryFilter { all, finished, cancelled }

class FlightHistoryScreen extends StatefulWidget {
  const FlightHistoryScreen({super.key});

  @override
  State<FlightHistoryScreen> createState() => _FlightHistoryScreenState();
}

class _FlightHistoryScreenState extends State<FlightHistoryScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  List<FlightHistoryItem> _itemsFor(List<FlightHistoryItem> all) {
    switch (_filter) {
      case _HistoryFilter.all:
        return all;
      case _HistoryFilter.finished:
        return all
            .where((item) => item.status == HistoryStatus.finished)
            .toList();
      case _HistoryFilter.cancelled:
        return all
            .where((item) => item.status == HistoryStatus.cancelled)
            .toList();
    }
  }

  String get _emptyText {
    switch (_filter) {
      case _HistoryFilter.cancelled:
        return 'Belum ada penerbangan yang dibatalkan.';
      case _HistoryFilter.finished:
        return 'Belum ada penerbangan yang selesai.';
      case _HistoryFilter.all:
        return 'Belum ada riwayat penerbangan.';
    }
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
          'Riwayat Penerbangan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: bookingsChanged,
        builder: (context, _, __) {
          final items = _itemsFor(loadFlightHistory());

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Semua',
                      selected: _filter == _HistoryFilter.all,
                      onTap: () =>
                          setState(() => _filter = _HistoryFilter.all),
                    ),
                    const SizedBox(width: 10),
                    _FilterChip(
                      label: 'Selesai',
                      selected: _filter == _HistoryFilter.finished,
                      onTap: () =>
                          setState(() => _filter = _HistoryFilter.finished),
                    ),
                    const SizedBox(width: 10),
                    _FilterChip(
                      label: 'Dibatalkan',
                      selected: _filter == _HistoryFilter.cancelled,
                      onTap: () =>
                          setState(() => _filter = _HistoryFilter.cancelled),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            _emptyText,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 16),
                        itemBuilder: (context, index) =>
                            _HistoryCard(item: items[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFDDEBFF) : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? blue : const Color(0xFFBDBDBD),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: navy,
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final FlightHistoryItem item;

  const _HistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final finished = item.status == HistoryStatus.finished;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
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
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${item.airline} · ${item.flightNumber}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 3),
                decoration: BoxDecoration(
                  color: finished
                      ? const Color(0xFFBFD6F2)
                      : const Color(0xFFFAD4D4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  finished ? 'Selesai' : 'Dibatalkan',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: finished ? navy : const Color(0xFFB42318),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.fromCode,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              Text(
                item.toCode,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.dateLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: navy,
                ),
              ),
              Text(
                'Booking ${item.bookingCode}',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}