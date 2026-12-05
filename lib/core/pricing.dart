const int baggagePricePerKg = 50000;
const int baggageServiceFee = 5000;
const List<int> baggageOptions = [0, 5, 10, 15];

String formatRupiah(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();

  for (int i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write('.');
  }

  return 'Rp $buffer';
}