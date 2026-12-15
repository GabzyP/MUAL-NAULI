import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/mual_nauli_app_bar.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    await context.read<AuthProvider>().loadAdminUsers(
          query: _searchController.text,
        );
  }

  Future<void> _showEditDialog(UserModel target) async {
    final nameController = TextEditingController(text: target.nama);
    final phoneController = TextEditingController(text: target.telepon);
    String? dialogError;
    bool isSaving = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Edit akun pengguna',
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (dialogError != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.statusBatalBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.err.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          dialogError!,
                          style: GoogleFonts.figtree(
                            fontSize: 13,
                            color: AppColors.err,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    Text(
                      'Nama lengkap',
                      style: GoogleFonts.figtree(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      maxLength: 120,
                      decoration: const InputDecoration(
                        counterText: '',
                        hintText: 'Masukkan nama pengguna',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nomor WhatsApp',
                      style: GoogleFonts.figtree(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: 081234567890',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                OutlinedButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          setDialogState(() {
                            isSaving = true;
                            dialogError = null;
                          });
                          try {
                            await this.context
                                .read<AuthProvider>()
                                .adminUpdateUserProfile(
                                  targetUserId: target.id,
                                  nama: nameController.text,
                                  telepon: phoneController.text,
                                );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop(true);
                            }
                          } on AuthException catch (e) {
                            setDialogState(() {
                              isSaving = false;
                              dialogError = e.message;
                            });
                          } catch (_) {
                            setDialogState(() {
                              isSaving = false;
                              dialogError = 'Gagal memperbarui akun pengguna.';
                            });
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    phoneController.dispose();

    if (saved == true && mounted) {
      final currentUser = context.read<AuthProvider>().currentUser;
      await Future.wait([
        context.read<ProductProvider>().loadCatalog(),
        if (currentUser != null)
          context.read<ProductProvider>().loadMyProducts(currentUser),
      ]);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data akun pengguna berhasil diperbarui.')),
      );
    }
  }

  Future<void> _confirmDelete(UserModel target) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Hapus akun pengguna?',
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          content: Text(
            'Akun "${target.nama}" (${target.telepon}) beserta seluruh produk dan pesanannya akan dihapus permanen.',
            style: GoogleFonts.figtree(fontSize: 14.5, color: AppColors.ink),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.err,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      final deleted = await context
          .read<AuthProvider>()
          .adminDeleteUserAccount(targetUserId: target.id);
      if (!mounted) return;
      if (deleted) {
        final currentUser = context.read<AuthProvider>().currentUser;
        await Future.wait([
          context.read<ProductProvider>().loadCatalog(),
          if (currentUser != null) ...[
            context.read<ProductProvider>().loadMyProducts(currentUser),
            context.read<OrderProvider>().loadOrders(currentUser),
          ],
        ]);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Akun "${target.nama}" berhasil dihapus.')),
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus akun pengguna.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final currentUser = auth.currentUser;

    if (currentUser == null || !currentUser.isAdmin) {
      return Scaffold(
        appBar: MualNauliAppBar(showBackButton: true, user: currentUser),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Akses ditolak. Halaman ini hanya untuk admin.',
              textAlign: TextAlign.center,
              style: GoogleFonts.figtree(
                fontSize: 15,
                color: AppColors.err,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    final users = auth.adminUsers;

    return Scaffold(
      appBar: MualNauliAppBar(showBackButton: true, user: currentUser),
      body: RefreshIndicator(
        color: AppColors.green,
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pemantauan akun pengguna',
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Kelola nama, nomor WhatsApp, atau hapus akun pengguna terdaftar.',
                style: GoogleFonts.figtree(
                  fontSize: 14,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Cari nama atau nomor WhatsApp',
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                  _refresh();
                                },
                              )
                            : null,
                      ),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _refresh(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Cari'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (auth.isLoadingAdminUsers)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.green),
                  ),
                )
              else if (users.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      'Tidak ada akun pengguna yang sesuai.',
                      style: GoogleFonts.figtree(
                        fontSize: 15,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: users.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final account = users[index];
                    final isSelf = account.id == currentUser.id;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: account.isAdmin
                                      ? AppColors.green
                                      : AppColors.badgeFill,
                                  child: Text(
                                    account.initial,
                                    style: GoogleFonts.bricolageGrotesque(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: account.isAdmin
                                          ? AppColors.gold
                                          : AppColors.green,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${account.nama}${isSelf ? ' (Anda)' : ''}',
                                        style: GoogleFonts.bricolageGrotesque(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'WA: ${account.telepon}',
                                        style: GoogleFonts.figtree(
                                          fontSize: 13.5,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: account.isAdmin
                                        ? AppColors.flashFill
                                        : AppColors.badgeFill,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    account.isAdmin ? 'admin' : 'pengguna',
                                    style: GoogleFonts.figtree(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: account.isAdmin
                                          ? AppColors.statusMenungguFg
                                          : AppColors.green,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${account.jumlahProduk} produk · ${account.jumlahPesanan} pesanan'
                              '${account.dibuatPada.isNotEmpty ? ' · Bergabung ${account.dibuatPada}' : ''}',
                              style: GoogleFonts.figtree(
                                fontSize: 12.5,
                                color: AppColors.muted,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _showEditDialog(account),
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 16),
                                    label: const Text('Ubah'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: isSelf
                                        ? null
                                        : () => _confirmDelete(account),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.err,
                                      side: BorderSide(
                                        color: isSelf
                                            ? AppColors.line
                                            : AppColors.err
                                                .withValues(alpha: 0.55),
                                        width: 1.5,
                                      ),
                                    ),
                                    icon: const Icon(Icons.delete_outline,
                                        size: 16),
                                    label: const Text('Hapus'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
