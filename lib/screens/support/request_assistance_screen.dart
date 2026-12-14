import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/assistance_request.dart';
import '../../widgets/main_button.dart';
import '../../widgets/register_field.dart';
import 'request_status_screen.dart';

class RequestAssistanceScreen extends StatefulWidget {
  const RequestAssistanceScreen({super.key});

  @override
  State<RequestAssistanceScreen> createState() =>
      _RequestAssistanceScreenState();
}

class _RequestAssistanceScreenState
    extends State<RequestAssistanceScreen> {
  final _formKey = GlobalKey<FormState>();

  int selectedType = 0;
  bool _sending = false;

  final locationController = TextEditingController(
    text: 'Terminal 2, Pintu Keberangkatan',
  );
  final noteController = TextEditingController();

  @override
  void dispose() {
    locationController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _sending = true);

    try {
      await submitAssistanceRequest(
        type: assistanceTypes[selectedType],
        location: locationController.text.trim(),
        note: noteController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permintaan bantuan terkirim.')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const RequestStatusScreen(),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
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
          'Request Assistance',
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
                        'Pilih jenis bantuan yang dibutuhkan',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (int i = 0;
                              i < assistanceTypes.length;
                              i++)
                            _TypeChip(
                              label: assistanceTypes[i].label,
                              selected: i == selectedType,
                              onTap: () {
                                setState(() {
                                  selectedType = i;
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      RegisterField(
                        label: 'Lokasi / Terminal',
                        hint: 'Terminal 2, Pintu Keberangkatan',
                        controller: locationController,
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Lokasi wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Catatan tambahan',
                        style: TextStyle(
                          fontSize: 14,
                          color: navy,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 9),
                      TextField(
                        controller: noteController,
                        minLines: 6,
                        maxLines: 6,
                        decoration: InputDecoration(
                          hintText: 'Tulis kebutuhan khusus anda',
                          hintStyle: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                          contentPadding: const EdgeInsets.all(12),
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
                            borderSide: const BorderSide(color: blue),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Material(
                        color: Colors.white,
                        elevation: 2,
                        shadowColor: navy.withOpacity(0.2),
                        surfaceTintColor: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const RequestStatusScreen(
                                  openedFromForm: true,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0ECFB),
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.history,
                                    color: blue,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 18),
                                const Expanded(
                                  child: Text(
                                    'Lihat status permintaan sebelumnya',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: navy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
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
            horizontal: 22,
            vertical: 12,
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