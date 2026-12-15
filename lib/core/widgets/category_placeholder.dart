import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/category_utils.dart';

class CategoryPlaceholder extends StatelessWidget {
  final String kategori;
  final double height;

  const CategoryPlaceholder({
    super.key,
    required this.kategori,
    this.height = 170,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: CategoryUtils.placeholderGradient(kategori),
      ),
      alignment: Alignment.center,
      child: Text(
        CategoryUtils.label(kategori),
        textAlign: TextAlign.center,
        style: GoogleFonts.bricolageGrotesque(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: Colors.white.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}
