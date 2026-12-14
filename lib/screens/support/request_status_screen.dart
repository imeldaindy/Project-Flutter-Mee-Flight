import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/assistance_request.dart';
import '../../widgets/main_button.dart';
import 'request_assistance_screen.dart';

class RequestStatusScreen extends StatefulWidget {
  /// True kalau dibuka dari formulir, supaya tombol "Buat Permintaan Baru"
  /// cukup kembali ke formulir (tidak menumpuk layar).
  final bool openedFromForm;

  const RequestStatusScreen({super.key, this.openedFromForm = false});

  @override
  State<RequestStatusScreen> createState() =>
      _RequestStatusScreenState();
}

class _RequestStatusScreenState extends State<RequestStatusScreen> {
  // 0 = Semua, 1 = Diproses, 2 = Selesai
  int filter = 0;

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await loadAssistanceRequests();

      if (!mounted) return;
      setState(() => _error = null);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _load();
  }

  List<AssistanceRequest> get _filtered {
    return assistanceRequests.where((request) {
      switch (filter) {
        case 1:
          return request.status == AssistanceStatus.processing;
        case 2:
          return request.status == AssistanceStatus.done;
        default:
          return true;
      }
    }).toList();
  }

  void _newRequest() {
    if (widget.openedFromForm) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const RequestAssistanceScreen(),
        ),
      );
    }
  }

  Widget _buildBody(List<AssistanceRequest> requests) {
    if (_loading && assistanceRequests.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && assistanceRequests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFD32F2F),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _retry,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (requests.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada permintaan.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      itemCount: requests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return _RequestCard(request: requests[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final requests = _filtered;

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
          'Status Request',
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Semua',
                    selected: filter == 0,
                    onTap: () => setState(() => filter = 0),
                  ),
                  const SizedBox(width: 12),
                  _FilterChip(
                    label: 'Diproses',
                    selected: filter == 1,
                    onTap: () => setState(() => filter = 1),
                  ),
                  const SizedBox(width: 12),
                  _FilterChip(
                    label: 'Selesai',
                    selected: filter == 2,
                    onTap: () => setState(() => filter = 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(child: _buildBody(requests)),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: MainButton(
                text: 'Buat Permintaan Baru',
                onPressed: _newRequest,
              ),
            ),
          ],
        ),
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
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? blue : const Color(0xFFBDBDBD),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 26,
            vertical: 11,
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: navy,
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final AssistanceRequest request;

  const _RequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final processing = request.status == AssistanceStatus.processing;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  request.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _StatusBadge(processing: processing),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${request.terminal} · ${request.timeLabel}',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          if (processing) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                SizedBox(
                  width: 8,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: blue,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Permintaan sedang diproses',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool processing;

  const _StatusBadge({required this.processing});

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}