import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/user_model.dart';
import '../theme/app_colors.dart';

class MualNauliAppBar extends StatelessWidget implements PreferredSizeWidget {
  final UserModel? user;
  final VoidCallback? onBrandTap;
  final VoidCallback? onLoginTap;
  final VoidCallback? onRegisterTap;
  final VoidCallback? onProfileTap;
  final bool showBackButton;

  const MualNauliAppBar({
    super.key,
    this.user,
    this.onBrandTap,
    this.onLoginTap,
    this.onRegisterTap,
    this.onProfileTap,
    this.showBackButton = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.green,
      automaticallyImplyLeading: showBackButton,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).maybePop(),
              tooltip: 'Kembali',
            )
          : null,
      titleSpacing: showBackButton ? 0 : 16,
      title: GestureDetector(
        onTap: onBrandTap,
        child: Text(
          'MUAL NAULI',
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.gold,
            letterSpacing: 0.3,
          ),
        ),
      ),
      actions: [
        if (user == null) ...[
          if (onLoginTap != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: OutlinedButton(
                onPressed: onLoginTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  minimumSize: const Size(0, 38),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Masuk'),
              ),
            ),
          if (onRegisterTap != null) ...[
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 11, bottom: 11, right: 14),
              child: ElevatedButton(
                onPressed: onRegisterTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.ink,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  minimumSize: const Size(0, 38),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Daftar'),
              ),
            ),
          ] else
            const SizedBox(width: 14),
        ] else ...[
          Center(
            child: GestureDetector(
              onTap: onProfileTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  'Halo, ${user!.firstName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.figtree(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (onProfileTap != null)
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 12, right: 14),
              child: OutlinedButton.icon(
                onPressed: onProfileTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.person_outline, size: 16),
                label: const Text('Profil'),
              ),
            )
          else
            const SizedBox(width: 14),
        ],
      ],
    );
  }
}
