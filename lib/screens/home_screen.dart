import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/category_utils.dart';
import '../core/utils/phone_utils.dart';
import '../core/widgets/product_card.dart';
import '../data/models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onGoToLogin;
  final VoidCallback onGoToRegister;
  final VoidCallback onGoToAddProduct;
  final void Function(ProductModel product) onOrderProduct;

  const HomeScreen({
    super.key,
    required this.onGoToLogin,
    required this.onGoToRegister,
    required this.onGoToAddProduct,
    required this.onOrderProduct,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _catalogSectionKey = GlobalKey();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<ProductProvider>();
      _searchController.text = provider.searchQuery;
      provider.loadCatalog();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _scrollToCatalog() {
    final targetContext = _catalogSectionKey.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _selectCategoryAndScroll(String kategori) async {
    await context.read<ProductProvider>().setCategory(kategori);
    _scrollToCatalog();
  }

  Future<void> _openWhatsApp(ProductModel product) async {
    final uri = PhoneUtils.buildWhatsAppUri(
      sellerPhone: product.penjualTelepon,
      sellerName: product.penjualNama,
      productName: product.nama,
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka WhatsApp di perangkat ini.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka WhatsApp di perangkat ini.'),
          ),
        );
      }
    }
  }

  void _handleOrderTap(ProductModel product) {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      auth.setFlash('Silakan masuk terlebih dahulu.');
      widget.onGoToLogin();
      return;
    }
    widget.onOrderProduct(product);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final productProvider = context.watch<ProductProvider>();
    final currentYear = DateTime.now().year;

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: () => productProvider.loadCatalog(),
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroSection(auth),
            _buildCatalogSection(productProvider),
            _buildEducationSection(),
            _buildFooter(currentYear),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(AuthProvider auth) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.green, AppColors.heroEnd],
        ),
      ),
      child: CustomPaint(
        painter: _HeroDiagonalLinesPainter(),
        child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 36, 20, 38),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Langsung dari sawah kelompok tani kami',
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Beli bibit padi, gabah, dan beras dari petani sekitar. Hubungi penjual atau buat pesanan secara langsung.',
                  style: GoogleFonts.figtree(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.94),
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    ElevatedButton(
                      onPressed: _scrollToCatalog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.ink,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Lihat produk'),
                    ),
                    if (!auth.isLoggedIn)
                      OutlinedButton(
                        onPressed: widget.onGoToRegister,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 1.8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Daftar untuk berjualan'),
                      )
                    else
                      OutlinedButton(
                        onPressed: widget.onGoToAddProduct,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 1.8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('+ Tambah produk'),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                Column(
                  children: [
                    _HeroCategoryCard(
                      label: 'Bibit padi',
                      subtitle: 'Benih unggul siap tanam',
                      onTap: () => _selectCategoryAndScroll('bibit'),
                    ),
                    const SizedBox(height: 10),
                    _HeroCategoryCard(
                      label: 'Gabah',
                      subtitle: 'Hasil panen segar dari sawah',
                      onTap: () => _selectCategoryAndScroll('gabah'),
                    ),
                    const SizedBox(height: 10),
                    _HeroCategoryCard(
                      label: 'Beras',
                      subtitle: 'Beras bersih siap konsumsi',
                      onTap: () => _selectCategoryAndScroll('beras'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    );
  }

  Widget _buildCatalogSection(ProductProvider productProvider) {
    final products = productProvider.catalogProducts;
    final selected = productProvider.selectedCategory;

    return Container(
      key: _catalogSectionKey,
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Produk kelompok tani',
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: CategoryUtils.filterTabs.entries.map((entry) {
                final isSelected = selected == entry.key;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => productProvider.setCategory(entry.key),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.green : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isSelected ? AppColors.green : AppColors.green,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        entry.value,
                        style: GoogleFonts.figtree(
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.green,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari nama produk atau penjual',
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              productProvider.setSearchQuery('');
                              setState(() {});
                            },
                            tooltip: 'Hapus pencarian',
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {});
                    productProvider.setSearchQuery(value);
                  },
                  onSubmitted: (value) {
                    productProvider.setSearchQuery(value);
                  },
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    productProvider.setSearchQuery(_searchController.text);
                  },
                  child: const Text('Cari'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (productProvider.isLoadingCatalog)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.green),
              ),
            )
          else if (products.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'Belum ada produk yang sesuai.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.figtree(
                    fontSize: 15,
                    color: AppColors.muted,
                  ),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 600;
                if (!isWide) {
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return ProductCard(
                        product: product,
                        onOrderTap: () => _handleOrderTap(product),
                        onWhatsAppTap: () => _openWhatsApp(product),
                      );
                    },
                  );
                }

                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: products.map((product) {
                    return SizedBox(
                      width: (constraints.maxWidth - 16) / 2,
                      child: ProductCard(
                        product: product,
                        onOrderTap: () => _handleOrderTap(product),
                        onWhatsAppTap: () => _openWhatsApp(product),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEducationSection() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Apa bedanya bibit, gabah, dan beras?',
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 20),
          _buildInfoParagraph(
            'Bibit padi',
            ' adalah benih yang dipilih untuk ditanam di sawah.',
          ),
          const SizedBox(height: 14),
          _buildInfoParagraph(
            'Gabah',
            ' adalah padi yang baru dipanen dan belum digiling.',
          ),
          const SizedBox(height: 14),
          _buildInfoParagraph(
            'Beras',
            ' adalah gabah yang sudah digiling dan dibersihkan dari kulit.',
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(8),
              border: const Border(
                left: BorderSide(color: AppColors.gold, width: 6),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Text(
              'Ingin berjualan? Daftar, masuk, lalu klik Tambah produk.',
              style: GoogleFonts.figtree(
                fontSize: 15,
                color: AppColors.ink,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoParagraph(String boldPrefix, String body) {
    return RichText(
      text: TextSpan(
        style: GoogleFonts.figtree(
          fontSize: 15.5,
          color: AppColors.ink,
          height: 1.55,
        ),
        children: [
          TextSpan(
            text: boldPrefix,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: body),
        ],
      ),
    );
  }

  Widget _buildFooter(int year) {
    return Container(
      width: double.infinity,
      color: AppColors.green,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Text(
        'Â© $year Mual Nauli. Dikelola oleh kelompok tani.',
        textAlign: TextAlign.center,
        style: GoogleFonts.figtree(
          fontSize: 13.5,
          color: AppColors.footerText,
        ),
      ),
    );
  }
}

class _HeroCategoryCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _HeroCategoryCard({
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
              right: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
              left: const BorderSide(color: AppColors.gold, width: 6),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.figtree(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroDiagonalLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.16)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    // Garis miring tipis (serupa repeating-linear-gradient 176deg pada style.css)
    const spacing = 50.0;
    final slopeOffset = math.tan(4 * math.pi / 180) * size.width;
    for (double y = -slopeOffset; y < size.height + spacing; y += spacing) {
      canvas.drawLine(
        Offset(0, y + slopeOffset),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
