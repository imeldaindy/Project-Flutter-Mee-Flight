const List<String> idTypes = ['KTP', 'Paspor'];

const List<String> passengerCategories = ['Dewasa', 'Anak', 'Bayi'];

String? validateIdNumber(String idType, String? value) {
  final text = value?.trim() ?? '';

  if (text.isEmpty) return 'Nomor identitas wajib diisi';

  if (idType == 'KTP') {
    if (!RegExp(r'^[0-9]{16}$').hasMatch(text)) {
      return 'Nomor KTP harus 16 digit angka';
    }
  } else if (!RegExp(r'^[A-Za-z0-9]{6,9}$').hasMatch(text)) {
    return 'Nomor paspor tidak valid';
  }

  return null;
}