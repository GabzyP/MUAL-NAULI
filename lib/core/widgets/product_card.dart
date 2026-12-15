import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/product_model.dart';
import '../theme/app_colors.dart';
import '../utils/category_utils.dart';
import '../utils/currency_utils.dart';
import '../utils/image_storage_utils.dart';
import 'category_placeholder.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final bool isAdminManageMode;
  final VoidCallback? onOrderTap;
  final VoidCallback? onWhatsAppTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  const ProductCard({
    super.key,
    required this.product,
    this.isAdminManageMode = false,
    this.onOrderTap,
    this.onWhatsAppTap,
    this.onEditTap,
    this.onDeleteTap,
  });

  Widget _buildImage() {
    final foto = product.foto?.trim();
    if (foto != null && foto.isNotEmpty) {
      if (ImageStorageUtils.isRemoteUrl(foto)) {
        return Image.network(
          foto,
          width: double.infinity,
          height: 170,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return SizedBox(
              height: 170,
              width: double.infinity,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.green,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (_, _, _) =>
              CategoryPlaceholder(kategori: product.kategori, height: 170),
        );
      }
      final file = File(foto);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: double.infinity,
          height: 170,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              CategoryPlaceholder(kategori: product.kategori, height: 170),
        );
      }
    }
    return CategoryPlaceholder(kategori: product.kategori, height: 170);
  }

  @override
  Widget build(BuildContext context) {
    final hasDescription =
        product.deskripsi != null && product.deskripsi!.trim().isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildImage(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.badgeFill,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    CategoryUtils.label(product.kategori),
                    style: GoogleFonts.figtree(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.nama,
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: CurrencyUtils.rupiah(product.harga),
                        style: GoogleFonts.figtree(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.green2,
                        ),
                      ),
                      TextSpan(
                        text: ' / ${product.satuan}',
                        style: GoogleFonts.figtree(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isAdminManageMode
                      ? 'Stok ${product.stok} ${product.satuan}'
                      : 'Stok ${product.stok} ${product.satuan} Â· ${product.penjualNama}',
                  style: GoogleFonts.figtree(
                    fontSize: 13.5,
                    color: AppColors.muted,
                  ),
                ),
                if (hasDescription && !isAdminManageMode) ...[
                  const SizedBox(height: 8),
                  Text(
                    product.deskripsi!,
                    style: GoogleFonts.figtree(
                      fontSize: 14,
                      color: AppColors.ink,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (isAdminManageMode)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onEditTap,
                          child: const Text('Ubah'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onDeleteTap,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.err,
                          ),
                          child: const Text('Hapus'),
                        ),
                      ),
                    ],
                  )
                else if (product.isAvailable)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onOrderTap,
                          child: const Text('Pesan'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: onWhatsAppTap,
                        child: const Text('WhatsApp'),
                      ),
                    ],
                  )
                else
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.badgeFill,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Stok habis',
                      style: GoogleFonts.figtree(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.green,
                      ),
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
