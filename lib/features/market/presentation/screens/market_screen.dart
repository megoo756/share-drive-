import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/features/market/domain/entities/market_entity.dart';
import 'package:share_drive/features/market/presentation/providers/market_provider.dart';
import 'package:share_drive/features/market/presentation/screens/create_ad_screen.dart';
import 'package:share_drive/features/market/presentation/screens/ad_detail_screen.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  bool _locationDialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_locationDialogShown) {
        _locationDialogShown = true;
        _showLocationDialog();
      }
    });
  }

  void _showLocationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LocationDialog(
        onSelect: (nearby) {
          ref.read(marketFilterProvider.notifier).setScope(nearby);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filter = ref.watch(marketFilterProvider);
    final ads    = ref.watch(filteredAdsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColorsDark.background : AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ────────────────────────────────────
          SliverAppBar(
            floating: true,
            snap: true,
            pinned: false,
            automaticallyImplyLeading: false,
            title: Row(children: [
              Text('Market', style: AppTextStyles.headingLarge),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _showLocationDialog,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                      filter.isNearby
                          ? Icons.location_on
                          : Icons.public_rounded,
                      size: 12,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      filter.isNearby ? 'Nearby' : 'All Egypt',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.primary),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 14, color: AppColors.primary),
                  ]),
                ),
              ),
            ]),
            actions: [
              IconButton(
                icon: const Icon(Icons.tune_rounded),
                onPressed: () => _showFilters(context, ref),
              ),
            ],
          ),

          // ── Search bar ─────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: _SearchBar(isDark: isDark),
            ),
          ),

          // ── Category chips ─────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: MarketCategory.values.map((c) {
                  final sel = filter.category == c;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CategoryChip(
                      category: c,
                      selected: sel,
                      isDark: isDark,
                      onTap: () => ref
                          .read(marketFilterProvider.notifier)
                          .setCategory(sel ? null : c),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // ── Radius selector ────────────────────────────
          if (filter.isNearby)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _RadiusSelector(
                  radius: filter.radiusKm,
                  isDark: isDark,
                  onChanged: (r) => ref
                      .read(marketFilterProvider.notifier)
                      .setRadius(r),
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ── Sponsored section ──────────────────────────
          if (ads.sponsored.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.sponsored, size: 16),
                  const SizedBox(width: 6),
                  Text('Sponsored',
                      style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.sponsored)),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 220,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: ads.sponsored.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _SponsoredCard(
                    ad: ads.sponsored[i],
                    isDark: isDark,
                    onTap: () => _openDetail(context, ads.sponsored[i]),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],

          // ── Nearby section header ──────────────────────
          if (ads.nearby.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(children: [
                  const Icon(Icons.location_on_rounded,
                      color: AppColors.mapPickup, size: 16),
                  const SizedBox(width: 6),
                  Text('Nearby Ads',
                      style: AppTextStyles.labelMedium),
                ]),
              ),
            ),

          // ── All ads grid ───────────────────────────────
          ads.all.isEmpty
              ? SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'No ads yet',
                    subtitle: 'Be the first to post in this area!',
                    buttonLabel: 'Post an Ad',
                    onButton: () => _openCreateAd(context),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _AdCard(
                        ad: ads.all[i],
                        isDark: isDark,
                        onTap: () => _openDetail(context, ads.all[i]),
                      ),
                      childCount: ads.all.length,
                    ),
                  ),
                ),
        ],
      ),

      // ── FAB: Post ad ─────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateAd(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Post Ad',
            style: AppTextStyles.labelLarge
                .copyWith(color: Colors.white)),
      ),
    );
  }

  void _openCreateAd(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CreateAdScreen()),
    );
  }

  void _openDetail(BuildContext context, MarketAd ad) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AdDetailScreen(ad: ad)),
    );
  }

  void _showFilters(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(ref: ref),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Location Dialog
// ─────────────────────────────────────────────────────────
class _LocationDialog extends StatelessWidget {
  final void Function(bool nearby) onSelect;
  const _LocationDialog({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AlertDialog(
      backgroundColor: isDark ? AppColorsDark.surface : Colors.white,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Choose market scope'),
      content: const Text(
          'Do you want to see nearby ads or browse all Egypt?'),
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.location_on_rounded),
          label: const Text('Nearby'),
          onPressed: () {
            onSelect(true);
            Navigator.pop(context);
          },
        ),
        ElevatedButton.icon(
          icon: const Icon(Icons.public_rounded),
          label: const Text('All Egypt'),
          style: ElevatedButton.styleFrom(
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
          ),
          onPressed: () {
            onSelect(false);
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// Search bar
// ─────────────────────────────────────────────────────────
class _SearchBar extends ConsumerWidget {
  final bool isDark;
  const _SearchBar({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: isDark ? AppColorsDark.surface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColorsDark.border : AppColors.border,
        ),
      ),
      child: Row(children: [
        const SizedBox(width: 12),
        Icon(Icons.search,
            color: isDark ? AppColorsDark.textHint : AppColors.textHint,
            size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            onChanged: (q) =>
                ref.read(marketFilterProvider.notifier).setQuery(q),
            decoration: InputDecoration(
              hintText: 'Search cars, rooms, electronics...',
              hintStyle: TextStyle(
                color: isDark ? AppColorsDark.textHint : AppColors.textHint,
                fontSize: 14,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Category chip
// ─────────────────────────────────────────────────────────
class _CategoryChip extends StatelessWidget {
  final MarketCategory category;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;
  const _CategoryChip(
      {required this.category,
      required this.selected,
      required this.isDark,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : (isDark ? AppColorsDark.surface : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : (isDark ? AppColorsDark.border : AppColors.border),
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(category.emoji,
              style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            category.label,
            style: AppTextStyles.labelMedium.copyWith(
              color: selected
                  ? Colors.white
                  : (isDark
                      ? AppColorsDark.textPrimary
                      : AppColors.textPrimary),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Radius selector
// ─────────────────────────────────────────────────────────
class _RadiusSelector extends StatelessWidget {
  final double radius;
  final bool isDark;
  final ValueChanged<double> onChanged;
  const _RadiusSelector(
      {required this.radius,
      required this.isDark,
      required this.onChanged});

  static const _radii = [5.0, 10.0, 20.0, 50.0];

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(Icons.radar_rounded,
          size: 16,
          color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary),
      const SizedBox(width: 8),
      Text('Radius:',
          style: AppTextStyles.labelSmall.copyWith(
            color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
          )),
      const SizedBox(width: 8),
      Expanded(
        child: Row(
          children: _radii.map((r) {
            final sel = radius == r;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => onChanged(r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.primary
                        : (isDark
                            ? AppColorsDark.surface
                            : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sel
                          ? AppColors.primary
                          : (isDark
                              ? AppColorsDark.border
                              : AppColors.border),
                    ),
                  ),
                  child: Text(
                    '${r.toInt()} km',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: sel
                          ? Colors.white
                          : (isDark
                              ? AppColorsDark.textPrimary
                              : AppColors.textPrimary),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ]);
  }
}

// ─────────────────────────────────────────────────────────
// Sponsored card (horizontal)
// ─────────────────────────────────────────────────────────
class _SponsoredCard extends StatelessWidget {
  final MarketAd ad;
  final bool isDark;
  final VoidCallback onTap;
  const _SponsoredCard(
      {required this.ad, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          color: isDark ? AppColorsDark.surface : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: AppColors.sponsored.withOpacity(0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.sponsored.withOpacity(0.15),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Container(
                height: 110,
                color: ad.category.color.withOpacity(0.15),
                child: Center(
                  child: Text(ad.category.emoji,
                      style: const TextStyle(fontSize: 44)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.sponsored, size: 12),
                    const SizedBox(width: 4),
                    Text('Sponsored',
                        style: AppTextStyles.captionText.copyWith(
                            color: AppColors.sponsored)),
                  ]),
                  const SizedBox(height: 4),
                  Text(ad.title,
                      style: AppTextStyles.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('${ad.price.toStringAsFixed(0)} EGP',
                      style: AppTextStyles.headingSmall
                          .copyWith(color: AppColors.primary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Regular ad card (grid)
// ─────────────────────────────────────────────────────────
class _AdCard extends StatelessWidget {
  final MarketAd ad;
  final bool isDark;
  final VoidCallback onTap;
  const _AdCard(
      {required this.ad, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColorsDark.surface : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: AspectRatio(
                aspectRatio: 1.3,
                child: Container(
                  color: ad.category.color.withOpacity(0.12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: Text(ad.category.emoji,
                            style: const TextStyle(fontSize: 40)),
                      ),
                      if (ad.isNearby)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.mapPickup.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                              const Icon(Icons.location_on,
                                  color: Colors.white, size: 10),
                              const SizedBox(width: 2),
                              Text('${ad.distanceKm?.toStringAsFixed(1)} km',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(ad.title,
                        style: AppTextStyles.labelLarge,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(
                        '${ad.price.toStringAsFixed(0)} EGP',
                        style: AppTextStyles.headingSmall
                            .copyWith(color: AppColors.primary),
                      ),
                      Text(ad.location,
                          style: AppTextStyles.captionText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Filter sheet
// ─────────────────────────────────────────────────────────
class _FilterSheet extends StatelessWidget {
  final WidgetRef ref;
  const _FilterSheet({required this.ref});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColorsDark.surface : Colors.white,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColorsDark.divider : AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Sort By', style: AppTextStyles.headingSmall),
          const SizedBox(height: 12),
          ...SortOption.values.map((s) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(s.icon),
                title: Text(s.label),
                onTap: () {
                  ref.read(marketFilterProvider.notifier).setSort(s);
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    );
  }
}
