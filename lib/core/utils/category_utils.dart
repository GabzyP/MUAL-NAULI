import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// Pemetaan label dan gradien placeholder untuk kategori produk Mual Nauli.
class CategoryUtils {
  CategoryUtils._();

  static const List<String> validKeys = ['bibit', 'gabah', 'beras'];

  static const Map<String, String> labels = {
    'bibit': 'Bibit padi',
    'gabah': 'Gabah',
    'beras': 'Beras',
  };

  static const Map<String, String> filterTabs = {
    'semua': 'Semua',
    'bibit': 'Bibit padi',
    'gabah': 'Gabah',
    'beras': 'Beras',
  };

  static String label(String kategori) {
    return labels[kategori] ?? 'Lainnya';
  }

  static bool isValid(String kategori) {
    return validKeys.contains(kategori);
  }

  static LinearGradient placeholderGradient(String kategori) {
    switch (kategori) {
      case 'bibit':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.bibitStart, AppColors.bibitEnd],
        );
      case 'gabah':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.gabahStart, AppColors.gabahEnd],
        );
      case 'beras':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.berasStart, AppColors.berasEnd],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.green, AppColors.green2],
        );
    }
  }
}
