import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:printing/printing.dart';

import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/auth_store.dart';

const _orange = Color(0xFFF5821F);
const _background = Color(0xFFF1F4F9);
const _navyLight = Color(0xFF1B4B8F);
const _green = Color(0xFF1E8E4E);

// Samakan dengan alamat API di core/api_client.dart kalau berbeda.
const _apiBase = 'http://127.0.0.1:8000/api';

class AdminHomeScreen extends StatefulWidget {
  /// Halaman penumpang, dibuka lewat tombol di kanan atas.
  final Widget userHome;

  const AdminHomeScreen({super.key, required this.userHome});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  Map<String, dynamic>? _data;
  bool _failed = false;
  int _tab = 0;

  static const _titles = ['Ringkasan', 'Bantuan', 'Keluhan', 'Penerbangan'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final token = authToken;
    if (token == null) return;

    try {
      final data = await ApiClient.get('/admin/data', token: token);
      if (!mounted) return;
      setState(() {
        _data = Map<String, dynamic>.from(data);
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
      _showMessage('Gagal memuat data dari server.');
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _send(String path, Map<String, dynamic> body, String ok) async {
    final token = authToken;
    if (token == null) return;

    try {
      await ApiClient.post(path, body, token: token);
      if (!mounted) return;
      _showMessage(ok);
      await _load();
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal menyimpan. Coba lagi.');
    }
  }

  List<Map<String, dynamic>> _list(String key) {
    final raw = _data?[key] as List<dynamic>? ?? [];
    return raw.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<void> _editFlight(Map<String, dynamic> flight) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _FlightDialog(flight: flight),
    );
    if (result == null || !mounted) return;

    await _send('/admin/flights/${flight['id']}', result, 'Penerbangan diperbarui.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        toolbarHeight: 72,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [navy, _navyLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MEE-FLIGHT ADMIN',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 2,
                color: _orange,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _titles[_tab],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
          IconButton(
            tooltip: 'Tampilan penumpang (untuk keluar akun)',
            icon: const Icon(Icons.switch_account),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => widget.userHome),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _body(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFFE8D2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: _orange),
            label: 'Ringkasan',
          ),
          NavigationDestination(
            icon: Icon(Icons.accessible_outlined),
            selectedIcon: Icon(Icons.accessible, color: _orange),
            label: 'Bantuan',
          ),
          NavigationDestination(
            icon: Icon(Icons.report_outlined),
            selectedIcon: Icon(Icons.report, color: _orange),
            label: 'Keluhan',
          ),
          NavigationDestination(
            icon: Icon(Icons.flight_outlined),
            selectedIcon: Icon(Icons.flight, color: _orange),
            label: 'Penerbangan',
          ),
        ],
      ),
    );
  }

  Widget _body() {
    if (_data == null) {
      return Center(
        child: _failed
            ? ElevatedButton(onPressed: _load, child: const Text('Coba lagi'))
            : const CircularProgressIndicator(),
      );
    }

    final List<Widget> children;
    switch (_tab) {
      case 0:
        children = _summary();
        break;
      case 1:
        children = _assistance();
        break;
      case 2:
        children = _complaints();
        break;
      default:
        children = _flights();
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: children,
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    );
  }

  List<Widget> _summary() {
    final summary = Map<String, dynamic>.from(_data!['summary'] as Map);

    Widget stat(String label, String key, IconData icon, Color color, int? tab) {
      return Expanded(
        child: GestureDetector(
          onTap: tab == null ? null : () => setState(() => _tab = tab),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0x33FFFFFF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  '${summary[key]}',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [navy, _navyLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, Admin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Pantau bantuan, keluhan, dan penerbangan penumpang.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(Icons.support_agent, color: _orange, size: 44),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          stat('Bantuan diproses', 'assistance', Icons.accessible,
              const Color(0xFFF5821F), 1),
          const SizedBox(width: 12),
          stat('Keluhan diproses', 'complaints', Icons.report,
              const Color(0xFFE5484D), 2),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          stat('Penerbangan mendatang', 'flights', Icons.flight,
              const Color(0xFF2F6FDE), 3),
          const SizedBox(width: 12),
          stat('Pengguna terdaftar', 'users', Icons.people,
              const Color(0xFF1E8E4E), null),
        ],
      ),
    ];
  }

  List<Widget> _empty(IconData icon, String text) {
    return [
      Padding(
        padding: const EdgeInsets.only(top: 110),
        child: Column(
          children: [
            Icon(icon, size: 64, color: Colors.black26),
            const SizedBox(height: 12),
            Text(text, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    ];
  }

  Widget _badge(bool done) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: done ? const Color(0xFFE6F6EC) : const Color(0xFFFFF1E3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        done ? 'Selesai' : 'Diproses',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: done ? _green : _orange,
        ),
      ),
    );
  }

  Widget _ticketCard({
    required IconData icon,
    required String title,
    required String user,
    required String detail,
    required bool done,
    required VoidCallback onDone,
    Widget? extra,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: _orange),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user,
                      style: const TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _badge(done),
            ],
          ),
          const SizedBox(height: 12),
          Text(detail, style: const TextStyle(height: 1.4)),
          if (extra != null) ...[
            const SizedBox(height: 12),
            extra,
          ],
          if (!done) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onDone,
                icon: const Icon(Icons.check_circle_outline, size: 20),
                label: const Text('Tandai Selesai'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _assistance() {
    final items = _list('assistance');
    if (items.isEmpty) {
      return _empty(Icons.accessible, 'Belum ada permintaan bantuan.');
    }

    return items.map((item) {
      return _ticketCard(
        icon: Icons.accessible,
        title: '${item['title']}',
        user: '${item['user'] ?? '-'}',
        detail: 'Lokasi: ${item['location'] ?? '-'}\nCatatan: ${item['note'] ?? '-'}',
        done: item['status'] == 'done',
        onDone: () => _send(
          '/admin/assistance/${item['id']}/done',
          {},
          'Permintaan ditandai selesai.',
        ),
      );
    }).toList();
  }

  List<Widget> _complaints() {
    final items = _list('complaints');
    if (items.isEmpty) {
      return _empty(Icons.report, 'Belum ada tiket keluhan.');
    }

    return items.map((item) {
      final files = (item['attachments'] as List<dynamic>? ?? [])
          .map((f) => Map<String, dynamic>.from(f as Map))
          .toList();

      return _ticketCard(
        icon: Icons.report,
        title: '${item['code']} · ${item['title']}',
        user: '${item['user'] ?? '-'} · ${item['category']}',
        detail: '${item['description']}',
        extra: files.isEmpty ? null : _AttachmentStrip(files: files),
        done: item['status'] == 'done',
        onDone: () => _send(
          '/admin/complaints/${item['id']}/done',
          {},
          'Tiket ditandai selesai.',
        ),
      );
    }).toList();
  }

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: navy),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 12, color: navy)),
        ],
      ),
    );
  }

  List<Widget> _flights() {
    final items = _list('flights');
    if (items.isEmpty) {
      return _empty(Icons.flight, 'Belum ada penerbangan.');
    }

    return items.map((item) {
      return GestureDetector(
        onTap: () => _editFlight(item),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item['flight']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _orange,
                      ),
                    ),
                  ),
                  Text(
                    '${item['date']} ${item['time'] ?? ''}',
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${item['route']}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${item['user'] ?? '-'}',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _chip(Icons.apartment, 'Terminal ${item['terminal'] ?? '-'}'),
                        _chip(Icons.meeting_room, 'Gate ${item['gate'] ?? '-'}'),
                        _chip(Icons.airplanemode_active, '${item['aircraft'] ?? '-'}'),
                      ],
                    ),
                  ),
                  const Icon(Icons.edit, color: _orange),
                ],
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}

class _FlightDialog extends StatefulWidget {
  final Map<String, dynamic> flight;

  const _FlightDialog({required this.flight});

  @override
  State<_FlightDialog> createState() => _FlightDialogState();
}

class _FlightDialogState extends State<_FlightDialog> {
  late final _terminal = _controller('terminal');
  late final _gate = _controller('gate');
  late final _aircraft = _controller('aircraft');

  TextEditingController _controller(String key) {
    return TextEditingController(text: '${widget.flight[key] ?? ''}');
  }

  @override
  void dispose() {
    _terminal.dispose();
    _gate.dispose();
    _aircraft.dispose();
    super.dispose();
  }

  Widget _field(String label, TextEditingController controller, int max) {
    return TextField(
      controller: controller,
      maxLength: max,
      decoration: InputDecoration(labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.flight['flight']}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field('Terminal', _terminal, 10),
            _field('Gate', _gate, 10),
            _field('Pesawat', _aircraft, 100),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop<Map<String, dynamic>>(context, {
            'terminal': _terminal.text,
            'gate': _gate.text,
            'aircraft': _aircraft.text,
          }),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _AttachmentStrip extends StatelessWidget {
  final List<Map<String, dynamic>> files;

  const _AttachmentStrip({required this.files});

  Map<String, String> get _headers => {
        'Authorization': 'Bearer ${authToken ?? ''}',
      };

  String _url(Map<String, dynamic> file) =>
      '$_apiBase/admin/attachments/${file['id']}';

  /// Ekstensi dari nama file asli, misalnya "pdf" dari "tiket.pdf".
  String _ext(Map<String, dynamic> file) {
    final name = '${file['name'] ?? ''}'.toLowerCase();
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1);
  }

  bool _isImage(Map<String, dynamic> file) {
    final mime = '${file['mime'] ?? ''}'.toLowerCase();
    return mime.startsWith('image/') ||
        const ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(_ext(file));
  }

  bool _isPdf(Map<String, dynamic> file) {
    final mime = '${file['mime'] ?? ''}'.toLowerCase();
    return mime.contains('pdf') || _ext(file) == 'pdf';
  }

  /// Mengunduh PDF dengan token admin, lalu menampilkannya.
  Future<void> _openPdf(BuildContext context, Map<String, dynamic> file) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Membuka lampiran...')),
    );

    try {
      final response = await http.get(
        Uri.parse(_url(file)),
        headers: _headers,
      );

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final bytes = response.bodyBytes;
      messenger.hideCurrentSnackBar();

      await Printing.layoutPdf(
        name: '${file['name']}',
        onLayout: (_) async => bytes,
      );
    } catch (_) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('Lampiran tidak bisa dibuka. Coba lagi.')),
      );
    }
  }

  void _open(BuildContext context, Map<String, dynamic> file) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 40, bottom: 12),
              child: InteractiveViewer(
                child: Image.network(
                  _url(file),
                  headers: _headers,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) => progress == null
                      ? child
                      : const SizedBox(
                          height: 200,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                  errorBuilder: (context, error, stack) => const SizedBox(
                    height: 200,
                    child: Center(
                      child: Text(
                        'Gambar tidak bisa dimuat.',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 12,
              right: 48,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  '${file['name']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumb(BuildContext context, Map<String, dynamic> file) {
    if (_isImage(file)) {
      return GestureDetector(
        onTap: () => _open(context, file),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            _url(file),
            headers: _headers,
            width: 96,
            height: 96,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => Container(
              width: 96,
              height: 96,
              color: _background,
              child: const Icon(Icons.broken_image, color: Colors.black38),
            ),
          ),
        ),
      );
    }

    final canOpen = _isPdf(file);

    return GestureDetector(
      onTap: () {
        if (canOpen) {
          _openPdf(context, file);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Format ini hanya bisa dibuka lewat admin web.'),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: _background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              canOpen ? Icons.picture_as_pdf : Icons.insert_drive_file,
              color: const Color(0xFFE5484D),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${file['name']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: navy),
                  ),
                  Text(
                    canOpen ? 'Ketuk untuk membuka' : 'Buka lewat admin web',
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lampiran (${files.length})',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: navy,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: files.map((file) => _thumb(context, file)).toList(),
        ),
      ],
    );
  }
}