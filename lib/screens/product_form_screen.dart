import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/category_utils.dart';
import '../core/utils/image_storage_utils.dart';
import '../core/widgets/mual_nauli_app_bar.dart';
import '../data/models/product_model.dart';
import '../data/repositories/auth_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? existingProduct;

  const ProductFormScreen({super.key, this.existingProduct});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final ImagePicker _picker = ImagePicker();
  late final TextEditingController _nameController;
  late final TextEditingController _unitController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _descriptionController;

  late String _selectedCategory;
  File? _pickedImageFile;
  String? _existingPhotoPath;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditMode => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProduct;
    _nameController = TextEditingController(text: existing?.nama ?? '');
    _selectedCategory = existing?.kategori ?? 'bibit';
    _unitController = TextEditingController(text: existing?.satuan ?? 'kg');
    _priceController = TextEditingController(
      text: existing != null ? existing.harga.round().toString() : '',
    );
    _stockController = TextEditingController(
      text: existing != null ? existing.stok.toString() : '',
    );
    _descriptionController =
        TextEditingController(text: existing?.deskripsi ?? '');
    _existingPhotoPath = existing?.foto;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() {
      _errorMessage = null;
    });
    try {
      final picked = await _picker.pickImage(source: source);
      if (picked == null) return;

      final file = File(picked.path);
      await ImageStorageUtils.validateImageFile(file);
      if (!mounted) return;
      setState(() {
        _pickedImageFile = file;
      });
    } on ImageValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Foto gagal diunggah.';
      });
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) {
      setState(() {
        _errorMessage = 'Silakan masuk terlebih dahulu untuk mengelola produk.';
      });
      return;
    }

    final nama = _nameController.text.trim();
    final satuan = _unitController.text.trim();
    final harga = double.tryParse(_priceController.text.trim());
    final stok = int.tryParse(_stockController.text.trim());
    final deskripsi = _descriptionController.text.trim();

    if (nama.isEmpty ||
        nama.length > 160 ||
        !CategoryUtils.isValid(_selectedCategory) ||
        satuan.isEmpty ||
        satuan.length > 30 ||
        harga == null ||
        harga < 0 ||
        stok == null ||
        stok < 0) {
      setState(() {
        _errorMessage = 'Periksa kembali data produk.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      String? uploadedPhotoUrl;
      if (_pickedImageFile != null) {
        uploadedPhotoUrl = await ImageStorageUtils.uploadProductImage(
          sourceFile: _pickedImageFile!,
          userId: user.id,
        );
      }

      if (!mounted) return;
      final provider = context.read<ProductProvider>();

      if (_isEditMode) {
        await provider.updateProduct(
          actor: user,
          productId: widget.existingProduct!.id,
          nama: nama,
          kategori: _selectedCategory,
          satuan: satuan,
          harga: harga,
          stok: stok,
          deskripsi: deskripsi,
          newFotoPath: uploadedPhotoUrl,
        );
      } else {
        await provider.createProduct(
          actor: user,
          nama: nama,
          kategori: _selectedCategory,
          satuan: satuan,
          harga: harga,
          stok: stok,
          deskripsi: deskripsi,
          foto: uploadedPhotoUrl,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil disimpan.')),
      );
      Navigator.of(context).pop(true);
    } on ImageValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } on UnauthorizedException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Periksa kembali data produk.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget? _buildPhotoPreview() {
    Widget? imageWidget;
    if (_pickedImageFile != null && _pickedImageFile!.existsSync()) {
      imageWidget = Image.file(
        _pickedImageFile!,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    } else if (_existingPhotoPath != null &&
        _existingPhotoPath!.trim().isNotEmpty) {
      final path = _existingPhotoPath!.trim();
      if (ImageStorageUtils.isRemoteUrl(path)) {
        imageWidget = Image.network(
          path,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        );
      } else {
        final existingFile = File(path);
        if (existingFile.existsSync()) {
          imageWidget = Image.file(
            existingFile,
            fit: BoxFit.cover,
            width: double.infinity,
          );
        }
      }
    }

    if (imageWidget == null) return null;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 140),
          child: imageWidget,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isLoggedIn) {
      return Scaffold(
        appBar: MualNauliAppBar(
          showBackButton: true,
          user: auth.currentUser,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Silakan masuk terlebih dahulu untuk mengelola produk.',
              textAlign: TextAlign.center,
              style: GoogleFonts.figtree(
                fontSize: 15,
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    final photoPreview = _buildPhotoPreview();

    return Scaffold(
      appBar: MualNauliAppBar(
        showBackButton: true,
        user: auth.currentUser,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isEditMode ? 'Ubah produk' : 'Tambah produk',
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.statusBatalBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.err.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: GoogleFonts.figtree(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.err,
                          ),
                        ),
                      ),
                    ],
                    _fieldLabel('Nama produk'),
                    TextField(
                      controller: _nameController,
                      maxLength: 160,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        counterText: '',
                        hintText: 'Contoh: Beras Pandan Wangi',
                      ),
                    ),
                    const SizedBox(height: 14),
                    _fieldLabel('Kategori'),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      items: CategoryUtils.labels.entries
                          .map(
                            (entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Satuan'),
                              TextField(
                                controller: _unitController,
                                maxLength: 30,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  counterText: '',
                                  hintText: 'kg',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Harga (Rp)'),
                              TextField(
                                controller: _priceController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  hintText: '15000',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _fieldLabel('Stok'),
                    TextField(
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: '10',
                      ),
                    ),
                    const SizedBox(height: 14),
                    _fieldLabel('Deskripsi'),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Keterangan singkat kualitas atau panen (opsional)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _fieldLabel('Foto (JPG/PNG/WebP, maksimal 3 MB)'),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isSaving
                                ? null
                                : () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined,
                                size: 18),
                            label: const Text('Galeri'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isSaving
                                ? null
                                : () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined,
                                size: 18),
                            label: const Text('Kamera'),
                          ),
                        ),
                      ],
                    ),
                    ?photoPreview,
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _save,
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Simpan produk'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(false),
                        child: const Text('Batal'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.figtree(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
