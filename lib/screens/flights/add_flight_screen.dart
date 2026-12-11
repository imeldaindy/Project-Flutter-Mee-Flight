import 'package:flutter/material.dart';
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

  Future<TimeOfDay?> _pickTime(TimeOfDay? current) {
    return showTimePicker(
      context: context,
      initialTime: current ?? const TimeOfDay(hour: 8, minute: 0),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true,
          ),
          child: child!,
        );
      },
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

  void _save() {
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

    addBooking(booking);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Penerbangan ditambahkan.')),
    );

    Navigator.pop(context, booking);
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
                                final picked = await _pickTime(departTime);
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
                                final picked = await _pickTime(arriveTime);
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
                text: 'Simpan Penerbangan',
                onPressed: _save,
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