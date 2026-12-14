import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../core/date_text.dart';
import '../../models/airline.dart';
import '../../models/booking.dart';
import '../../models/booking_store.dart';
import '../../widgets/main_button.dart';
import '../../widgets/register_field.dart';

class AddFlightScreen extends StatefulWidget {
  final int initialAirlineIndex;
  final String initialCode;

  const AddFlightScreen({
    super.key,
    this.initialAirlineIndex = 0,
    this.initialCode = '',
  });

  @override
  State<AddFlightScreen> createState() => _AddFlightScreenState();
}

class _AddFlightScreenState extends State<AddFlightScreen> {
  final _formKey = GlobalKey<FormState>();

  late int airlineIndex;
  int fromIndex = 0; // SUB
  int toIndex = 1; // CGK

  DateTime? date;
  TimeOfDay? departTime;
  TimeOfDay? arriveTime;

  late final TextEditingController bookingController;
  final flightNumberController = TextEditingController();
  final nameController = TextEditingController();

  String? formError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    airlineIndex = widget.initialAirlineIndex;
    bookingController = TextEditingController(text: widget.initialCode);
  }

  @override
  void dispose() {
    bookingController.dispose();
    flightNumberController.dispose();
    nameController.dispose();
    super.dispose();
  }

  InputDecoration _decoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: blue),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          color: navy,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _airportDropdown({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        DropdownButtonFormField<int>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down),
          decoration: _decoration(),
          style: const TextStyle(fontSize: 14, color: navy),
          items: [
            for (int i = 0; i < airports.length; i++)
              DropdownMenuItem(
                value: i,
                child: Text(
                  '${airports[i].code} · ${airports[i].city}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (selected) {
            if (selected == null) return;
            onChanged(selected);
          },
        ),
      ],
    );
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  String _timeText(TimeOfDay time) => '${_two(time.hour)}:${_two(time.minute)}';

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );

    if (picked != null) {
      setState(() => date = picked);
    }
  }

  /// Memilih jam lewat lembar kecil dari bawah (jam dan menit berupa daftar).
  Future<TimeOfDay?> _pickTime(String title, TimeOfDay? current) {
    return showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _TimeSheet(
        title: title,
        initial: current ?? const TimeOfDay(hour: 8, minute: 0),
      ),
    );
  }

  String _durationText(int minutes) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;

    if (hours == 0) return '${rest}m';
    if (rest == 0) return '${hours}j';
    return '${hours}j ${rest}m';
  }

  /// Check-in dibuka 24 jam sebelum berangkat; setelah berangkat selesai.
  TripStatus _statusFor(DateTime departure) {
    final now = DateTime.now();

    if (!now.isBefore(departure)) return TripStatus.finished;
    if (departure.difference(now) <= const Duration(hours: 24)) {
      return TripStatus.checkInOpen;
    }
    return TripStatus.notOpen;
  }

  Future<void> _save() async {
    if (_saving) return;

    final formOk = _formKey.currentState!.validate();

    final d = date;
    final dep = departTime;
    final arr = arriveTime;

    String? error;

    if (d == null || dep == null || arr == null) {
      error = 'Pilih tanggal, jam berangkat, dan jam tiba.';
    } else if (fromIndex == toIndex) {
      error = 'Bandara asal dan tujuan tidak boleh sama.';
    }

    setState(() => formError = error);

    if (!formOk || error != null || d == null || dep == null || arr == null) {
      return;
    }

    final airline = airlines[airlineIndex];
    final code = bookingController.text.trim().toUpperCase();

    if (bookingExists(airline: airline.name, code: code)) {
      setState(() {
        formError = 'Kode booking ini sudah terdaftar untuk maskapai tersebut.';
      });
      return;
    }

    final departure = DateTime(d.year, d.month, d.day, dep.hour, dep.minute);
    var arrival = DateTime(d.year, d.month, d.day, arr.hour, arr.minute);

    // Kalau jam tiba lebih awal dari jam berangkat, berarti esok harinya.
    if (!arrival.isAfter(departure)) {
      arrival = arrival.add(const Duration(days: 1));
    }

    final boarding = departure.subtract(const Duration(minutes: 40));
    final from = airports[fromIndex];
    final to = airports[toIndex];

    final booking = Booking(
      code: code,
      airline: airline.name,
      airlineLogo: airline.logo,
      flightNumber: flightNumberController.text.trim().toUpperCase(),
      aircraft: '-',
      status: _statusFor(departure),
      fromCode: from.code,
      fromName: from.name,
      fromCity: from.city,
      toCode: to.code,
      toName: to.name,
      toCity: to.city,
      dateLabel: formatShortDateId(d),
      year: d.year,
      departTime: _timeText(dep),
      arriveTime: _timeText(arr),
      duration: _durationText(arrival.difference(departure).inMinutes),
      routeType: 'Langsung',
      travelClass: 'Economy',
      baggage: '20 kg / orang',
      terminal: '-',
      gate: '-',
      boardingTime: '${_two(boarding.hour)}:${_two(boarding.minute)}',
      boardingGroup: '-',
      passengers: [
        Passenger(name: nameController.text.trim(), isPrimary: true),
      ],
    );

    setState(() {
      formError = null;
      _saving = true;
    });

    try {
      final saved = await addBooking(booking, departure: departure);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Penerbangan ditambahkan.')),
      );

      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => formError = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = date;
    final dep = departTime;
    final arr = arriveTime;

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
          'Tambah Penerbangan',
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
                        'Masukkan data sesuai tiket dari maskapai.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _label('Maskapai'),
                      DropdownButtonFormField<int>(
                        value: airlineIndex,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down),
                        decoration: _decoration(),
                        style: const TextStyle(fontSize: 14, color: navy),
                        items: [
                          for (int i = 0; i < airlines.length; i++)
                            DropdownMenuItem(
                              value: i,
                              child: Text(airlines[i].name),
                            ),
                        ],
                        onChanged: (selected) {
                          if (selected == null) return;
                          setState(() => airlineIndex = selected);
                        },
                      ),
                      const SizedBox(height: 22),
                      RegisterField(
                        label: 'Nomor penerbangan',
                        hint: 'GA 315',
                        controller: flightNumberController,
                        isRequired: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nomor penerbangan wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      RegisterField(
                        label: 'Kode booking',
                        hint: 'K7P2QX',
                        controller: bookingController,
                        isRequired: true,
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) {
                            return 'Kode booking wajib diisi';
                          }
                          if (!RegExp(r'^[A-Za-z0-9]{5,8}$').hasMatch(text)) {
                            return 'Kode booking terdiri dari 5 sampai 8 huruf atau angka';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      _airportDropdown(
                        label: 'Bandara asal',
                        value: fromIndex,
                        onChanged: (value) =>
                            setState(() => fromIndex = value),
                      ),
                      const SizedBox(height: 22),
                      _airportDropdown(
                        label: 'Bandara tujuan',
                        value: toIndex,
                        onChanged: (value) =>
                            setState(() => toIndex = value),
                      ),
                      const SizedBox(height: 22),
                      _PickerField(
                        label: 'Tanggal berangkat',
                        hint: 'Pilih tanggal',
                        valueText:
                            d == null ? null : '${formatShortDateId(d)} ${d.year}',
                        icon: Icons.calendar_today_outlined,
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: 22),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _PickerField(
                              label: 'Jam berangkat',
                              hint: 'Pilih jam',
                              valueText: dep == null ? null : _timeText(dep),
                              icon: Icons.schedule,
                              onTap: () async {
                                final picked = await _pickTime(
                                  'Jam berangkat',
                                  departTime,
                                );
                                if (picked != null) {
                                  setState(() => departTime = picked);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _PickerField(
                              label: 'Jam tiba',
                              hint: 'Pilih jam',
                              valueText: arr == null ? null : _timeText(arr),
                              icon: Icons.schedule,
                              onTap: () async {
                                final picked = await _pickTime(
                                  'Jam tiba',
                                  arriveTime,
                                );
                                if (picked != null) {
                                  setState(() => arriveTime = picked);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      RegisterField(
                        label: 'Nama penumpang',
                        hint: 'Sesuai KTP',
                        controller: nameController,
                        isRequired: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama penumpang wajib diisi';
                          }
                          return null;
                        },
                      ),
                      if (formError != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          formError!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFD32F2F),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: MainButton(
                text: _saving ? 'Menyimpan...' : 'Simpan Penerbangan',
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lembar pilih jam: dua pilihan biasa (Jam 00-23 dan Menit 00-59).
class _TimeSheet extends StatefulWidget {
  final String title;
  final TimeOfDay initial;

  const _TimeSheet({required this.title, required this.initial});

  @override
  State<_TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<_TimeSheet> {
  late int hour;
  late int minute;

  @override
  void initState() {
    super.initState();
    hour = widget.initial.hour;
    minute = widget.initial.minute;
  }

  InputDecoration _decoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: blue),
      ),
    );
  }

  Widget _numberField({
    required String label,
    required int value,
    required int count,
    required ValueChanged<int> onChanged,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: navy,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          DropdownButtonFormField<int>(
            value: value,
            isExpanded: true,
            menuMaxHeight: 300,
            icon: const Icon(Icons.keyboard_arrow_down),
            decoration: _decoration(),
            style: const TextStyle(fontSize: 16, color: navy),
            items: [
              for (int i = 0; i < count; i++)
                DropdownMenuItem(
                  value: i,
                  child: Text(i.toString().padLeft(2, '0')),
                ),
            ],
            onChanged: (selected) {
              if (selected == null) return;
              onChanged(selected);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _numberField(
                  label: 'Jam',
                  value: hour,
                  count: 24,
                  onChanged: (value) => setState(() => hour = value),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: Text(
                    ':',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                ),
                _numberField(
                  label: 'Menit',
                  value: minute,
                  count: 60,
                  onChanged: (value) => setState(() => minute = value),
                ),
              ],
            ),
            const SizedBox(height: 24),
            MainButton(
              text: 'Pilih',
              onPressed: () => Navigator.pop(
                context,
                TimeOfDay(hour: hour, minute: minute),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  final String label;
  final String hint;
  final String? valueText;
  final IconData icon;
  final VoidCallback onTap;

  const _PickerField({
    required this.label,
    required this.hint,
    required this.valueText,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = valueText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: navy,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFCCCCCC)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    valueText ?? hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: hasValue ? navy : Colors.grey,
                    ),
                  ),
                ),
                Icon(icon, size: 20, color: const Color(0xFF64748B)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}