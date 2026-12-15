import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class FlashBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;

  const FlashBanner({
    super.key,
    required this.message,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.flashFill,
        borderRadius: BorderRadius.circular(8),
        border: const Border(
          left: BorderSide(color: AppColors.gold, width: 5),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(Icons.close, size: 18, color: AppColors.ink),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              tooltip: 'Tutup',
            ),
        ],
      ),
    );
  }
}
