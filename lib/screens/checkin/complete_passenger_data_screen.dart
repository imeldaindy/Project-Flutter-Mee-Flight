import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../core/passenger_rules.dart';
import '../../models/booking.dart';
import '../../models/booking_store.dart';
import '../../widgets/checkin_stepper.dart';
import '../../widgets/date_field.dart';
import '../../widgets/dropdown_field.dart';
import '../../widgets/main_button.dart';
import '../../widgets/register_field.dart';

class CompletePassengerDataScreen extends StatefulWidget {
  final Booking booking;
  final Passenger passenger;

  const CompletePassengerDataScreen({
    super.key,
    required this.booking,
    required this.passenger,
  });

  @override
  State<CompletePassengerDataScreen> createState() =>
      _CompletePassengerDataScreenState();
}

class _CompletePassengerDataScreenState
    extends State<CompletePassengerDataScreen> {
  final _formKey = GlobalKey<FormState>();

  late String idType;
  late final TextEditingController idNumberController;
  late final TextEditingController birthController;

  bool _saving = false;
  String? _error;

  Booking get booking => widget.booking;
  Passenger get passenger => widget.passenger;

  @override
  void initState() {
    super.initState();
    idType = idTypes.contains(passenger.idType)
        ? passenger.idType
        : idTypes.first;
    idNumberController =
        TextEditingController(text: passenger.idNumber);
    birthController =
        TextEditingController(text: passenger.birthDate);
  }

  @override
  void dispose() {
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
      await updatePassengerData(
        passenger,
        idType: idType,
        idNumber: idNumberController.text.trim(),
        birthDate: birthController.text.trim(),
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
          'Lengkapi Data',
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
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: CheckInStepper(currentStep: 0),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Penumpang di booking ${booking.code}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildPassengerCard(),
                      const SizedBox(height: 24),
                      DropdownField(
                        label: 'Jenis Identitas',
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
                        label: 'Nomor Identitas',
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
                        label: 'Tanggal Lahir',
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
                    text: _saving ? 'Menyimpan...' : 'Simpan & Lanjut',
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

  Widget _buildPassengerCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6EBF2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B2E5C),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: blue,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFE0ECFB),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.person_outline,
              color: blue,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  passenger.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${passenger.category} · ${booking.flightNumber} · ${booking.fromCode}-${booking.toCode}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}