import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/utils/location_utils.dart';
import 'package:share_drive/features/market/domain/entities/market_entity.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class AdDetailScreen extends ConsumerStatefulWidget {
  final MarketAd ad;
  const AdDetailScreen({super.key, required this.ad});

  @override
  ConsumerState<AdDetailScreen> createState() => _AdDetailScreenState();
}

class _AdDetailScreenState extends ConsumerState<AdDetailScreen> {
  bool _isFavorited = false;

  @override
  Widget build(BuildContext context) {
    final ad     = widget.ad;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColorsDark.background : AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Image Header ───────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () => setState(() => _isFavorited = !_isFavorited),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _isFavorited ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: _isFavorited ? AppColors.error : Colors.white,
                    size: 20,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Container(
                  margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.share_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: ad.category.color.withOpacity(0.15),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: Text(ad.category.emoji,
                          style: const TextStyle(fontSize: 80)),
                    ),
                    if (ad.isSponsored)
                      Positioned(
                        top: 16,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.sponsored,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.star_rounded,
                                color: Colors.white, size: 12),
                            const SizedBox(width: 4),
                            Text('Sponsored',
                                style: AppTextStyles.labelSmall
                                    .copyWith(color: Colors.white)),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // ── Content ────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(ad.title,
                            style: AppTextStyles.headingLarge),
                      ),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(
                          '${ad.price.toStringAsFixed(0)} EGP',
                          style: AppTextStyles.headingLarge
                              .copyWith(color: AppColors.primary),
                        ),
                        if (ad.negotiable)
                          Text('Negotiable',
                              style: AppTextStyles.labelSmall
                                  .copyWith(color: AppColors.success)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Meta row
                  Row(children: [
                    StatusChip(
                      label: ad.category.label,
                      color: ad.category.color,
                      icon: Icons.category_outlined,
                    ),
                    const SizedBox(width: 8),
                    if (ad.distanceKm != null)
                      StatusChip(
                        label: '${ad.distanceKm!.toStringAsFixed(1)} km away',
                        color: AppColors.mapPickup,
                        icon: Icons.location_on_outlined,
                      ),
                    if (ad.isVerified) ...[
                      const SizedBox(width: 8),
                      const StatusChip(
                        label: 'Verified',
                        color: AppColors.verified,
                        icon: Icons.verified_rounded,
                      ),
                    ],
                  ]),
                  const SizedBox(height: 6),

                  // Time + views
                  Row(children: [
                    Icon(Icons.access_time_rounded,
                        size: 13,
                        color: isDark ? AppColorsDark.textHint : AppColors.textHint),
                    const SizedBox(width: 4),
                    Text(LocationUtils.timeAgo(ad.createdAt),
                        style: AppTextStyles.captionText),
                    const SizedBox(width: 16),
                    Icon(Icons.remove_red_eye_outlined,
                        size: 13,
                        color: isDark ? AppColorsDark.textHint : AppColors.textHint),
                    const SizedBox(width: 4),
                    Text('${ad.views} views',
                        style: AppTextStyles.captionText),
                    const SizedBox(width: 16),
                    Icon(Icons.favorite_border_rounded,
                        size: 13,
                        color: isDark ? AppColorsDark.textHint : AppColors.textHint),
                    const SizedBox(width: 4),
                    Text('${ad.favorites}',
                        style: AppTextStyles.captionText),
                  ]),
                  const Divider(height: 28),

                  // Description
                  Text('Description', style: AppTextStyles.headingSmall),
                  const SizedBox(height: 8),
                  Text(ad.description,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDark
                            ? AppColorsDark.textSecondary
                            : AppColors.textSecondary,
                        height: 1.6,
                      )),
                  const Divider(height: 28),

                  // Location
                  Text('Location', style: AppTextStyles.headingSmall),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColorsDark.surface : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? AppColorsDark.border : AppColors.border,
                      ),
                    ),
                    child: Row(children: [
                      const Icon(Icons.location_on_rounded,
                          color: AppColors.mapDestination, size: 20),
                      const SizedBox(width: 10),
                      Text(ad.location, style: AppTextStyles.bodyMedium),
                    ]),
                  ),
                  const Divider(height: 28),

                  // Seller
                  Text('Seller', style: AppTextStyles.headingSmall),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColorsDark.surface : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? AppColorsDark.border : AppColors.border,
                      ),
                    ),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: Text(
                          ad.sellerName.isNotEmpty
                              ? ad.sellerName[0].toUpperCase()
                              : '?',
                          style: AppTextStyles.headingSmall
                              .copyWith(color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Text(ad.sellerName,
                                  style: AppTextStyles.labelLarge),
                              if (ad.isVerified) ...[
                                const SizedBox(width: 6),
                                const Icon(Icons.verified_rounded,
                                    color: AppColors.verified, size: 14),
                              ],
                            ]),
                            Row(children: [
                              const Icon(Icons.star_rounded,
                                  color: Colors.amber, size: 13),
                              const SizedBox(width: 3),
                              Text('${ad.sellerRating}',
                                  style: AppTextStyles.bodySmall),
                            ]),
                          ],
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 100), // CTA space
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom CTA ──────────────────────────────────
      bottomNavigationBar: Container(
        color: isDark ? AppColorsDark.surface : Colors.white,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Row(children: [
          // WhatsApp / Call
          Expanded(
            child: AppButton(
              label: 'WhatsApp',
              icon: Icons.chat_rounded,
              outlined: true,
              height: 48,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Opening WhatsApp...')),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(
              label: 'Call Seller',
              icon: Icons.phone_rounded,
              height: 48,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Calling ${ad.sellerPhone}...')),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
