/// Utilitas pemformatan mata uang Rupiah (contoh: 15000 -> "Rp 15.000").
class CurrencyUtils {
  CurrencyUtils._();

  static String rupiah(num amount) {
    final isNegative = amount < 0;
    final rounded = amount.abs().round().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < rounded.length; i++) {
      final positionFromRight = rounded.length - i;
      buffer.write(rounded[i]);
      if (positionFromRight > 1 && positionFromRight % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '-' : ''}Rp ${buffer.toString()}';
  }
}
