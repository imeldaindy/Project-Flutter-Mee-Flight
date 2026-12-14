import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../models/auth_store.dart';
import 'admin_home_screen.dart';

/// Memilih tampilan sesuai akun: petugas melihat halaman admin,
/// penumpang melihat [child] (halaman utama yang sudah ada).
class RoleGate extends StatefulWidget {
  final Widget child;

  const RoleGate({super.key, required this.child});

  @override
  State<RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<RoleGate> {
  late final Future<bool> _isAdmin = _check();

  Future<bool> _check() async {
    final token = authToken;
    if (token == null) return false;

    try {
      final data = await ApiClient.get('/admin/me', token: token);
      return data['is_admin'] == true;
    } catch (_) {
      // Ditolak (bukan petugas) atau server tidak terjangkau.
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isAdmin,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.data == true) {
          return AdminHomeScreen(userHome: widget.child);
        }

        return widget.child;
      },
    );
  }
}