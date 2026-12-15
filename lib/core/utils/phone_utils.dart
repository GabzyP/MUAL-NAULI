/// Utilitas normalisasi, validasi nomor WhatsApp, dan tautan wa.me.
class PhoneUtils {
  PhoneUtils._();

  static final RegExp _nonDigit = RegExp(r'\D+');

  /// Menghapus seluruh karakter non-digit dan mengganti awalan '0' menjadi '62'.
  /// Contoh: "0812-3456-7890" -> "6281234567890".
  static String normalize(String input) {
    final digits = input.replaceAll(_nonDigit, '');
    if (digits.startsWith('0')) {
      return '62${digits.substring(1)}';
    }
    return digits;
  }

  /// Validasi panjang nomor setelah normalisasi: minimal 9 digit dan maksimal 20 digit.
  static bool isValid(String input) {
    final normalized = normalize(input);
    return normalized.length >= 9 && normalized.length <= 20;
  }

  /// Membentuk URI tautan WhatsApp untuk menghubungi penjual produk.
  static Uri buildWhatsAppUri({
    required String sellerPhone,
    required String sellerName,
    required String productName,
  }) {
    final normalizedPhone = normalize(sellerPhone);
    final message = 'Halo $sellerName, saya tertarik dengan $productName.';
    final encodedPhone = Uri.encodeComponent(normalizedPhone);
    final encodedText = Uri.encodeComponent(message);
    return Uri.parse('https://wa.me/$encodedPhone?text=$encodedText');
  }
}
