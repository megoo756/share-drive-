import 'package:flutter/material.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';

/// Reusable location picker row.
/// Shows a colored dot + address text + tap to change.
class LocationPickerWidget extends StatelessWidget {
  final String hint;
  final String? selectedAddress;
  final Color dotColor;
  final VoidCallback onTap;
  final bool isLoading;

  const LocationPickerWidget({
    super.key,
    required this.hint,
    this.selectedAddress,
    required this.dotColor,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedAddress != null && selectedAddress!.isNotEmpty;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasSelection ? dotColor.withOpacity(0.5) : AppColors.border,
            width: hasSelection ? 1.5 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 6),
          ],
        ),
        child: Row(
          children: [
            // Dot indicator
            Container(
              width: 12, height: 12,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),

            // Address text
            Expanded(
              child: isLoading
                  ? Row(children: [
                      SizedBox(
                        width: 14, height: 14,
                        child: CircularProgressIndicator(
                          color: dotColor, strokeWidth: 2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Detecting location...',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textHint)),
                    ])
                  : Text(
                      hasSelection ? selectedAddress! : hint,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: hasSelection
                            ? AppColors.textPrimary
                            : AppColors.textHint,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),

            // Edit icon
            if (hasSelection)
              const Icon(Icons.edit_outlined,
                  color: AppColors.textHint, size: 16),
            if (!hasSelection)
              const Icon(Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}

/// Vertical route connector — shows pickup dot → line → destination dot.
class RouteConnector extends StatelessWidget {
  final double lineHeight;
  const RouteConnector({super.key, this.lineHeight = 36});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircleAvatar(
            radius: 5, backgroundColor: AppColors.mapPickup),
        Container(
            width: 2,
            height: lineHeight,
            color: AppColors.divider),
        const CircleAvatar(
            radius: 5, backgroundColor: AppColors.mapDestination),
      ],
    );
  }
}
