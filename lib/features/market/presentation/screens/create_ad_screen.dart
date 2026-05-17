import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/market/domain/entities/market_entity.dart';
import 'package:share_drive/features/market/presentation/providers/market_provider.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class CreateAdScreen extends ConsumerStatefulWidget {
  const CreateAdScreen({super.key});

  @override
  ConsumerState<CreateAdScreen> createState() => _CreateAdScreenState();
}

class _CreateAdScreenState extends ConsumerState<CreateAdScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _titleCtrl  = TextEditingController();
  final _descCtrl   = TextEditingController();
  final _priceCtrl  = TextEditingController();
  final _locCtrl    = TextEditingController();

  MarketCategory _category = MarketCategory.electronics;
  bool _negotiable = true;
  AdBoostLevel _boost = AdBoostLevel.none;
  final List<String> _images = []; // mock image slots
  bool _submitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose();
    _priceCtrl.dispose(); _locCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await Future.delayed(const Duration(milliseconds: 800));

    final user = ref.read(currentUserProvider);
    final ad = MarketAd(
      id: 'ad_${DateTime.now().millisecondsSinceEpoch}',
      sellerId: user?.uid ?? 'u0',
      sellerName: user?.name ?? 'Unknown',
      sellerPhone: user?.phone ?? '',
      sellerRating: user?.rating ?? 5.0,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: double.tryParse(_priceCtrl.text) ?? 0,
      negotiable: _negotiable,
      category: _category,
      location: _locCtrl.text.trim().isEmpty ? 'Cairo' : _locCtrl.text.trim(),
      lat: 30.0444, lng: 31.2357,
      imageUrls: _images,
      boost: _boost,
      isSponsored: _boost != AdBoostLevel.none,
      isNearby: true, distanceKm: 1.0,
      createdAt: DateTime.now(),
    );

    ref.read(adsProvider.notifier).addAd(ad);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ad posted successfully! 🎉'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColorsDark.background : AppColors.background;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(title: const Text('Post an Ad')),
      body: LoadingOverlay(
        isLoading: _submitting,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Images ─────────────────────────────
                Text('Photos', style: AppTextStyles.headingSmall),
                const SizedBox(height: 10),
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      // Add button
                      GestureDetector(
                        onTap: () => setState(() {
                          if (_images.length < 6) _images.add(_category.emoji);
                        }),
                        child: Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: isDark ? AppColorsDark.surfaceAlt : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.4),
                              width: 1.5,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_photo_alternate_outlined,
                                  color: AppColors.primary, size: 28),
                              const SizedBox(height: 4),
                              Text('Add Photo',
                                  style: AppTextStyles.labelSmall
                                      .copyWith(color: AppColors.primary)),
                            ],
                          ),
                        ),
                      ),
                      // Uploaded images
                      ..._images.asMap().entries.map((e) => Stack(
                        children: [
                          Container(
                            width: 100,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: _category.color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(e.value,
                                  style: const TextStyle(fontSize: 36)),
                            ),
                          ),
                          Positioned(
                            top: 4, right: 14,
                            child: GestureDetector(
                              onTap: () => setState(() => _images.removeAt(e.key)),
                              child: Container(
                                width: 22, height: 22,
                                decoration: const BoxDecoration(
                                  color: AppColors.error,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 14),
                              ),
                            ),
                          ),
                        ],
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Category ───────────────────────────
                Text('Category', style: AppTextStyles.headingSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: MarketCategory.values
                      .where((c) => c != MarketCategory.all)
                      .map((c) {
                    final sel = _category == c;
                    return GestureDetector(
                      onTap: () => setState(() => _category = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: sel ? c.color : (isDark ? AppColorsDark.surface : Colors.white),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel ? c.color : (isDark ? AppColorsDark.border : AppColors.border),
                          ),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(c.emoji),
                          const SizedBox(width: 6),
                          Text(c.label,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: sel ? Colors.white : null,
                              )),
                        ]),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // ── Title ──────────────────────────────
                AppTextField(
                  label: 'Title *',
                  hint: 'e.g. iPhone 15 Pro Max 256GB',
                  controller: _titleCtrl,
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Title must be at least 3 characters'
                      : null,
                ),
                const SizedBox(height: 14),

                // ── Description ────────────────────────
                AppTextField(
                  label: 'Description *',
                  hint: 'Describe your item in detail...',
                  controller: _descCtrl,
                  maxLines: 4,
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Please add a description'
                      : null,
                ),
                const SizedBox(height: 14),

                // ── Price ──────────────────────────────
                Row(children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Price (EGP) *',
                      hint: '0',
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n <= 0) return 'Enter a valid price';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(children: [
                    Text('Negotiable', style: AppTextStyles.labelSmall),
                    Switch(
                      value: _negotiable,
                      onChanged: (v) => setState(() => _negotiable = v),
                    ),
                  ]),
                ]),
                const SizedBox(height: 14),

                // ── Location ───────────────────────────
                AppTextField(
                  label: 'Location',
                  hint: 'e.g. Nasr City, Cairo',
                  prefixIcon: Icons.location_on_outlined,
                  controller: _locCtrl,
                ),
                const SizedBox(height: 24),

                // ── Boost ──────────────────────────────
                Text('Boost Your Ad',
                    style: AppTextStyles.headingSmall),
                const SizedBox(height: 4),
                Text(
                  'Sponsored ads appear first and get 5x more views',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                ..._boostOptions.map((opt) {
                  final sel = _boost == opt.level;
                  return GestureDetector(
                    onTap: () => setState(() => _boost = opt.level),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: sel
                            ? opt.color.withOpacity(isDark ? 0.2 : 0.08)
                            : (isDark ? AppColorsDark.surface : Colors.white),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: sel ? opt.color : (isDark ? AppColorsDark.border : AppColors.border),
                          width: sel ? 1.8 : 1,
                        ),
                      ),
                      child: Row(children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: opt.color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(opt.icon, color: opt.color, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Text(opt.label,
                                    style: AppTextStyles.labelLarge),
                                const SizedBox(width: 8),
                                if (opt.price > 0)
                                  StatusChip(
                                    label: '${opt.price} EGP',
                                    color: opt.color,
                                  ),
                              ]),
                              Text(opt.desc,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
                                  )),
                            ],
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 22, height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: sel ? opt.color : Colors.transparent,
                            border: Border.all(
                              color: sel ? opt.color : (isDark ? AppColorsDark.border : AppColors.border),
                              width: 2,
                            ),
                          ),
                          child: sel
                              ? const Icon(Icons.check, size: 13, color: Colors.white)
                              : null,
                        ),
                      ]),
                    ),
                  );
                }),

                const SizedBox(height: 28),
                AppButton(
                  label: 'Post Ad${_boost != AdBoostLevel.none ? ' + Boost' : ''}',
                  icon: Icons.rocket_launch_rounded,
                  onPressed: _submitting ? null : _submit,
                  isLoading: _submitting,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BoostOpt {
  final AdBoostLevel level;
  final String label;
  final String desc;
  final double price;
  final Color color;
  final IconData icon;
  const _BoostOpt(this.level, this.label, this.desc, this.price, this.color, this.icon);
}

const _boostOptions = [
  _BoostOpt(AdBoostLevel.none,     'No Boost',     'Standard listing — free',                       0,   Color(0xFF9B9BB0), Icons.list_rounded),
  _BoostOpt(AdBoostLevel.basic,    'Basic Boost',  'Appear higher in results for 3 days',           29,  Color(0xFF0984E3), Icons.trending_up_rounded),
  _BoostOpt(AdBoostLevel.featured, 'Featured',     'Homepage spotlight + priority for 7 days',      69,  Color(0xFF6C5CE7), Icons.star_rounded),
  _BoostOpt(AdBoostLevel.premium,  'Premium Sponsored', 'Top of all results + sponsored badge 30 days', 149, Color(0xFFFFB300), Icons.workspace_premium_rounded),
];
