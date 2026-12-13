import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/auth_store.dart';
import '../../widgets/main_button.dart';
import '../../widgets/register_field.dart';
import 'login_screen.dart';

class PersonalDataScreen extends StatefulWidget {
  final RegistrationData registration;

  const PersonalDataScreen({super.key, required this.registration});

  @override
  State<PersonalDataScreen> createState() =>
      _PersonalDataScreenState();
}

class _PersonalDataScreenState
    extends State<PersonalDataScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  final ktpController = TextEditingController();
  final birthController = TextEditingController();
  final nationalityController =
      TextEditingController(text: 'Indonesia');

  DateTime? birthDate;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    nameController =
        TextEditingController(text: widget.registration.name);
  }

  @override
  void dispose() {
    nameController.dispose();
    ktpController.dispose();
    birthController.dispose();
    nationalityController.dispose();
    super.dispose();
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  Future<void> selectBirthDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: birthDate ?? DateTime(2000),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        birthDate = date;
        birthController.text =
            '${_two(date.day)} / ${_two(date.month)} / ${date.year}';
      });
    }
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    final date = birthDate;
    if (date == null) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await registerAccount(
        account: widget.registration,
        idName: nameController.text.trim(),
        idNumber: ktpController.text.trim(),
        birthDate: '${date.year}-${_two(date.month)}-${_two(date.day)}',
        nationality: nationalityController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun berhasil dibuat. Silakan masuk.'),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => LoginScreen(
            initialEmail: widget.registration.email,
          ),
        ),
        (route) => route.isFirst,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, size: 25),
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                        ),
                        const SizedBox(height: 20),
                        const Row(
                          children: [
                            Text(
                              '1 Akun',
                              style: TextStyle(
                                color: blue,
                                fontSize: 13,
                              ),
                            ),
                            SizedBox(width: 20),
                            Text(
                              '>',
                              style: TextStyle(color: Colors.grey),
                            ),
                            SizedBox(width: 20),
                            Text(
                              '2 Data diri',
                              style: TextStyle(
                                color: blue,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Informasi Akun',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Lengkapi data agar check-in lebih cepat',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 27),
                        RegisterField(
                          label: 'Nama Sesuai Identitas',
                          hint: 'Sesuai KTP/Paspor',
                          controller: nameController,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Nama wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 25),
                        RegisterField(
                          label: 'Nomor KTP / Paspor',
                          hint: '16 digit / nomor paspor',
                          controller: ktpController,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Nomor identitas wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 25),
                        const Text.rich(
                          TextSpan(
                            text: 'Tanggal Lahir',
                            style: TextStyle(
                              fontSize: 14,
                              color: navy,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(
                                text: ' *',
                                style: TextStyle(
                                  color: Color(0xFFE5484D),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 9),
                        TextFormField(
                          controller: birthController,
                          readOnly: true,
                          onTap: selectBirthDate,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Tanggal lahir wajib diisi';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: 'DD / MM / YYYY',
                            hintStyle: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: Colors.grey,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(
                                color: Color(0xFFCCCCCC),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(
                                color: blue,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        RegisterField(
                          label: 'Kewarganegaraan',
                          hint: 'Indonesia',
                          controller: nationalityController,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Kewarganegaraan wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      if (_error != null) ...[
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFD32F2F),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      MainButton(
                        text: _loading ? 'Memproses...' : 'Lanjutkan',
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}