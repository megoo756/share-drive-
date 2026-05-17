import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/features/market/domain/entities/market_entity.dart';

// ─────────────────────────────────────────────────────────
// Filter state
// ─────────────────────────────────────────────────────────
class MarketFilter {
  final bool isNearby;
  final double radiusKm;
  final MarketCategory? category;
  final String query;
  final SortOption sort;

  const MarketFilter({
    this.isNearby = true,
    this.radiusKm = 10,
    this.category,
    this.query = '',
    this.sort = SortOption.newest,
  });

  MarketFilter copyWith({
    bool? isNearby,
    double? radiusKm,
    MarketCategory? category,
    bool clearCategory = false,
    String? query,
    SortOption? sort,
  }) =>
      MarketFilter(
        isNearby: isNearby ?? this.isNearby,
        radiusKm: radiusKm ?? this.radiusKm,
        category: clearCategory ? null : (category ?? this.category),
        query: query ?? this.query,
        sort: sort ?? this.sort,
      );
}

// ─────────────────────────────────────────────────────────
// Filter notifier
// ─────────────────────────────────────────────────────────
class MarketFilterNotifier extends StateNotifier<MarketFilter> {
  MarketFilterNotifier() : super(const MarketFilter());

  void setScope(bool nearby) =>
      state = state.copyWith(isNearby: nearby);

  void setRadius(double km) =>
      state = state.copyWith(radiusKm: km);

  void setCategory(MarketCategory? c) =>
      state = state.copyWith(category: c, clearCategory: c == null);

  void setQuery(String q) =>
      state = state.copyWith(query: q);

  void setSort(SortOption s) =>
      state = state.copyWith(sort: s);
}

final marketFilterProvider =
    StateNotifierProvider<MarketFilterNotifier, MarketFilter>(
  (ref) => MarketFilterNotifier(),
);

// ─────────────────────────────────────────────────────────
// All ads provider (mock)
// ─────────────────────────────────────────────────────────
class AdsNotifier extends StateNotifier<List<MarketAd>> {
  AdsNotifier() : super(MockMarketData.ads);

  void addAd(MarketAd ad) => state = [ad, ...state];

  void removeAd(String id) =>
      state = state.where((a) => a.id != id).toList();

  void boostAd(String id, AdBoostLevel level) {
    state = state.map((a) {
      if (a.id != id) return a;
      return MarketAd(
        id: a.id, sellerId: a.sellerId, sellerName: a.sellerName,
        sellerPhone: a.sellerPhone, sellerRating: a.sellerRating,
        title: a.title, description: a.description, price: a.price,
        negotiable: a.negotiable, category: a.category,
        location: a.location, lat: a.lat, lng: a.lng,
        imageUrls: a.imageUrls, status: a.status,
        boost: level,
        isSponsored: level != AdBoostLevel.none,
        isVerified: a.isVerified,
        distanceKm: a.distanceKm, isNearby: a.isNearby,
        createdAt: a.createdAt, views: a.views, favorites: a.favorites,
      );
    }).toList();
  }
}

final adsProvider =
    StateNotifierProvider<AdsNotifier, List<MarketAd>>(
  (ref) => AdsNotifier(),
);

// ─────────────────────────────────────────────────────────
// Filtered + sorted ads (priority: sponsored → nearby → normal)
// ─────────────────────────────────────────────────────────
final filteredAdsProvider = Provider<SortedAds>((ref) {
  final allAds = ref.watch(adsProvider);
  final filter = ref.watch(marketFilterProvider);

  // 1. Base filter
  var filtered = allAds.where((ad) {
    // Category
    if (filter.category != null && filter.category != MarketCategory.all) {
      if (ad.category != filter.category) return false;
    }
    // Query
    if (filter.query.isNotEmpty) {
      final q = filter.query.toLowerCase();
      if (!ad.title.toLowerCase().contains(q) &&
          !ad.description.toLowerCase().contains(q) &&
          !ad.location.toLowerCase().contains(q)) {
        return false;
      }
    }
    // Radius (nearby mode)
    if (filter.isNearby && ad.distanceKm != null) {
      if (ad.distanceKm! > filter.radiusKm) return false;
    }
    return true;
  }).toList();

  // 2. Sort
  switch (filter.sort) {
    case SortOption.newest:
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      break;
    case SortOption.priceLow:
      filtered.sort((a, b) => a.price.compareTo(b.price));
      break;
    case SortOption.priceHigh:
      filtered.sort((a, b) => b.price.compareTo(a.price));
      break;
    case SortOption.nearest:
      filtered.sort((a, b) =>
          (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
      break;
    case SortOption.popular:
      filtered.sort((a, b) => b.views.compareTo(a.views));
      break;
  }

  // 3. Split into tiers
  final sponsored = filtered.where((a) => a.isSponsored).toList();
  final nearby    = filtered.where((a) => !a.isSponsored && a.isNearby).toList();
  final normal    = filtered.where((a) => !a.isSponsored).toList();

  return SortedAds(
    sponsored: sponsored,
    nearby: nearby,
    all: normal, // all non-sponsored (nearby + far) for the grid
  );
});
