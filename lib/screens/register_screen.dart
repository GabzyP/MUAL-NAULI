import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/mual_nauli_app_bar.dart';
import '../data/repositories/auth_repository.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
    });

    final auth = context.read<AuthProvider>();
    try {
      await auth.register(
        nama: _nameController.text,
        telepon: _phoneController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop('registered');
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.redirectToLogin) {
        auth.setFlash(e.message);
        Navigator.of(context).pop('go_login');
        return;
      }
      setState(() {
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Lengkapi nama, nomor WhatsApp yang valid, dan kata sandi minimal 6 karakter.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final year = DateTime.now().year;

    return Scaffold(
      appBar: MualNauliAppBar(
        showBackButton: true,
        user: auth.currentUser,
        onLoginTap: () => Navigator.of(context).pop('go_login'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(22),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Buat akun petani',
                                      style: GoogleFonts.bricolageGrotesque(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    if (_errorMessage != null) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        margin:
                                            const EdgeInsets.only(bottom: 14),
                                        decoration: BoxDecoration(
                                          color: AppColors.statusBatalBg,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: AppColors.err
                                                .withValues(alpha: 0.35),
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
                                    Text(
                                      'Nama petani atau kelompok tani',
                                      style: GoogleFonts.figtree(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _nameController,
                                      maxLength: 120,
                                      textInputAction: TextInputAction.next,
                                      decoration: const InputDecoration(
                                        counterText: '',
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Nomor WhatsApp',
                                      style: GoogleFonts.figtree(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _phoneController,
                                      keyboardType: TextInputType.phone,
                                      textInputAction: TextInputAction.next,
                                      decoration: const InputDecoration(
                                        hintText: '0812xxxxxxx',
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Kata sandi (minimal 6 karakter)',
                                      style: GoogleFonts.figtree(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _passwordController,
                                      obscureText: _obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _submit(),
                                      decoration: InputDecoration(
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            color: AppColors.muted,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            });
                                          },
                                          tooltip: _obscurePassword
                                              ? 'Tampilkan kata sandi'
                                              : 'Sembunyikan kata sandi',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 22),
                                    SizedBox(
                                      height: 48,
                                      child: ElevatedButton(
                                        onPressed:
                                            auth.isLoading ? null : _submit,
                                        child: auth.isLoading
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Text('Buat akun'),
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          'Sudah punya akun? ',
                                          style: GoogleFonts.figtree(
                                            fontSize: 15,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => Navigator.of(context)
                                              .pop('go_login'),
                                          child: Text(
                                            'Masuk',
                                            style: GoogleFonts.figtree(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.ink,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      color: AppColors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 22,
                      ),
                      child: Text(
                        'Â© $year Mual Nauli. Dikelola oleh kelompok tani.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.figtree(
                          fontSize: 13.5,
                          color: AppColors.footerText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
