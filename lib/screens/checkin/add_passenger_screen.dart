import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../core/passenger_rules.dart';
import '../../models/booking.dart';
import '../../models/booking_store.dart';
import '../../widgets/date_field.dart';
import '../../widgets/dropdown_field.dart';
import '../../widgets/main_button.dart';
import '../../widgets/register_field.dart';

class AddPassengerScreen extends StatefulWidget {
  final Booking booking;

  const AddPassengerScreen({super.key, required this.booking});

  @override
  State<AddPassengerScreen> createState() =>
      _AddPassengerScreenState();
}

class _AddPassengerScreenState extends State<AddPassengerScreen> {
  final _formKey = GlobalKey<FormState>();

  String category = passengerCategories.first;
  String idType = idTypes.first;

  final nameController = TextEditingController();
  final idNumberController = TextEditingController();
  final birthController = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    nameController.dispose();
    idNumberController.dispose();
    birthController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await addPassengerToBooking(
        widget.booking,
        Passenger(
          name: nameController.text.trim(),
          category: category,
          idType: idType,
          idNumber: idNumberController.text.trim(),
          birthDate: birthController.text.trim(),
        ),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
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
          'Tambahkan Penumpang',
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
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownField(
                        label: 'Kategori',
                        value: category,
                        items: passengerCategories,
                        onChanged: (value) {
                          setState(() {
                            category = value;
                          });
                        },
                      ),
                      const SizedBox(height: 22),
                      RegisterField(
                        label: 'Nama sesuai identitas',
                        hint: 'Nama lengkap',
                        controller: nameController,
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Nama wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      DropdownField(
                        label: 'Jenis identitas',
                        value: idType,
                        items: idTypes,
                        onChanged: (value) {
                          setState(() {
                            idType = value;
                          });
                        },
                      ),
                      const SizedBox(height: 22),
                      RegisterField(
                        label: 'Nomor identitas',
                        hint: '16 digit / nomor paspor',
                        controller: idNumberController,
                        keyboardType: idType == 'KTP'
                            ? TextInputType.number
                            : TextInputType.text,
                        validator: (value) =>
                            validateIdNumber(idType, value),
                      ),
                      const SizedBox(height: 22),
                      DateField(
                        label: 'Tanggal lahir',
                        controller: birthController,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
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
                    text: _saving ? 'Menyimpan...' : 'Simpan',
                    onPressed: save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}