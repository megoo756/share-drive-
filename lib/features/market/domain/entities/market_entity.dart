import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────
// Categories
// ─────────────────────────────────────────────────────────
enum MarketCategory {
  all, cars, realestate, electronics, furniture,
  clothes, jobs, services, animals, sports,
}

extension MarketCategoryX on MarketCategory {
  String get label {
    switch (this) {
      case MarketCategory.all:         return 'All';
      case MarketCategory.cars:        return 'Cars';
      case MarketCategory.realestate:  return 'Real Estate';
      case MarketCategory.electronics: return 'Electronics';
      case MarketCategory.furniture:   return 'Furniture';
      case MarketCategory.clothes:     return 'Clothes';
      case MarketCategory.jobs:        return 'Jobs';
      case MarketCategory.services:    return 'Services';
      case MarketCategory.animals:     return 'Animals';
      case MarketCategory.sports:      return 'Sports';
    }
  }

  String get emoji {
    switch (this) {
      case MarketCategory.all:         return '🛒';
      case MarketCategory.cars:        return '🚗';
      case MarketCategory.realestate:  return '🏠';
      case MarketCategory.electronics: return '📱';
      case MarketCategory.furniture:   return '🛋️';
      case MarketCategory.clothes:     return '👗';
      case MarketCategory.jobs:        return '💼';
      case MarketCategory.services:    return '🔧';
      case MarketCategory.animals:     return '🐾';
      case MarketCategory.sports:      return '⚽';
    }
  }

  Color get color {
    switch (this) {
      case MarketCategory.all:         return const Color(0xFF0052D4);
      case MarketCategory.cars:        return const Color(0xFF0052D4);
      case MarketCategory.realestate:  return const Color(0xFF00B894);
      case MarketCategory.electronics: return const Color(0xFF6C5CE7);
      case MarketCategory.furniture:   return const Color(0xFFFF8C42);
      case MarketCategory.clothes:     return const Color(0xFFE84393);
      case MarketCategory.jobs:        return const Color(0xFF0984E3);
      case MarketCategory.services:    return const Color(0xFFFFB300);
      case MarketCategory.animals:     return const Color(0xFF55EFC4);
      case MarketCategory.sports:      return const Color(0xFFE17055);
    }
  }
}

// ─────────────────────────────────────────────────────────
// Ad entity
// ─────────────────────────────────────────────────────────
enum AdStatus { active, pending, sold, expired }
enum AdBoostLevel { none, basic, featured, premium }

class MarketAd {
  final String id;
  final String sellerId;
  final String sellerName;
  final String sellerPhone;
  final double sellerRating;

  final String title;
  final String description;
  final double price;
  final bool negotiable;
  final MarketCategory category;
  final String location;
  final double lat;
  final double lng;
  final List<String> imageUrls; // emoji placeholders for mock
  final AdStatus status;
  final AdBoostLevel boost;
  final bool isSponsored;
  final bool isVerified;
  final double? distanceKm;
  final bool isNearby;
  final DateTime createdAt;
  final int views;
  final int favorites;

  const MarketAd({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.sellerPhone,
    this.sellerRating = 5.0,
    required this.title,
    required this.description,
    required this.price,
    this.negotiable = true,
    required this.category,
    required this.location,
    required this.lat,
    required this.lng,
    this.imageUrls = const [],
    this.status = AdStatus.active,
    this.boost = AdBoostLevel.none,
    this.isSponsored = false,
    this.isVerified = false,
    this.distanceKm,
    this.isNearby = false,
    required this.createdAt,
    this.views = 0,
    this.favorites = 0,
  });
}

// ─────────────────────────────────────────────────────────
// Sort options
// ─────────────────────────────────────────────────────────
enum SortOption { newest, priceLow, priceHigh, nearest, popular }

extension SortOptionX on SortOption {
  String get label {
    switch (this) {
      case SortOption.newest:    return 'Newest First';
      case SortOption.priceLow:  return 'Price: Low to High';
      case SortOption.priceHigh: return 'Price: High to Low';
      case SortOption.nearest:   return 'Nearest First';
      case SortOption.popular:   return 'Most Popular';
    }
  }

  IconData get icon {
    switch (this) {
      case SortOption.newest:    return Icons.schedule_rounded;
      case SortOption.priceLow:  return Icons.arrow_upward_rounded;
      case SortOption.priceHigh: return Icons.arrow_downward_rounded;
      case SortOption.nearest:   return Icons.location_on_rounded;
      case SortOption.popular:   return Icons.trending_up_rounded;
    }
  }
}

// ─────────────────────────────────────────────────────────
// Sorted ads result
// ─────────────────────────────────────────────────────────
class SortedAds {
  final List<MarketAd> sponsored;
  final List<MarketAd> nearby;
  final List<MarketAd> all;
  const SortedAds({
    required this.sponsored,
    required this.nearby,
    required this.all,
  });
}

// ─────────────────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────────────────
class MockMarketData {
  static List<MarketAd> get ads {
    final now = DateTime.now();
    return [
      // ── SPONSORED ─────────────────────────────────────
      MarketAd(
        id: 'ad_s1', sellerId: 'u1', sellerName: 'Ahmed Motors',
        sellerPhone: '01001234567', sellerRating: 4.9,
        title: 'Toyota Corolla 2021 — Excellent Condition',
        description: 'Full option, 1 owner, 45,000 km. Accident-free. Price negotiable for serious buyers.',
        price: 320000, negotiable: true,
        category: MarketCategory.cars, location: 'Nasr City, Cairo',
        lat: 30.0626, lng: 31.3419,
        isSponsored: true, boost: AdBoostLevel.premium, isVerified: true,
        isNearby: true, distanceKm: 1.2,
        createdAt: now.subtract(const Duration(hours: 2)),
        views: 342, favorites: 28,
      ),
      MarketAd(
        id: 'ad_s2', sellerId: 'u2', sellerName: 'Dream Properties',
        sellerPhone: '01112345678', sellerRating: 4.7,
        title: '3 BDR Apartment — Maadi, Cairo River View',
        description: 'Luxury 180 sqm apartment, 3rd floor, fully finished, prime location near metro.',
        price: 2800000, negotiable: true,
        category: MarketCategory.realestate, location: 'Maadi, Cairo',
        lat: 29.9602, lng: 31.2569,
        isSponsored: true, boost: AdBoostLevel.featured, isVerified: true,
        isNearby: true, distanceKm: 3.4,
        createdAt: now.subtract(const Duration(hours: 5)),
        views: 180, favorites: 45,
      ),
      // ── NEARBY ────────────────────────────────────────
      MarketAd(
        id: 'ad_n1', sellerId: 'u3', sellerName: 'Omar Mahmoud',
        sellerPhone: '01223456789', sellerRating: 4.5,
        title: 'iPhone 15 Pro Max 256GB — Black',
        description: 'Brand new, sealed box, official warranty. Selling for urgent travel.',
        price: 45000, negotiable: false,
        category: MarketCategory.electronics, location: 'Heliopolis, Cairo',
        lat: 30.0920, lng: 31.3203,
        isNearby: true, distanceKm: 2.1,
        createdAt: now.subtract(const Duration(hours: 8)),
        views: 95, favorites: 12,
      ),
      MarketAd(
        id: 'ad_n2', sellerId: 'u4', sellerName: 'Sara Hassan',
        sellerPhone: '01034567890', sellerRating: 4.8,
        title: 'Modern Sofa Set — 7 Pieces',
        description: 'Barely used, purchased 6 months ago. Moving out sale. Original price 28,000 EGP.',
        price: 15000, negotiable: true,
        category: MarketCategory.furniture, location: 'Zamalek, Cairo',
        lat: 30.0626, lng: 31.2197,
        isNearby: true, distanceKm: 4.7,
        createdAt: now.subtract(const Duration(hours: 12)),
        views: 67, favorites: 8,
      ),
      MarketAd(
        id: 'ad_n3', sellerId: 'u5', sellerName: 'Karim Ali',
        sellerPhone: '01145678901', sellerRating: 4.6,
        title: 'German Shepherd Puppy — 3 Months',
        description: 'Vaccinated, healthy, with papers. Ready for loving home.',
        price: 8000, negotiable: true,
        category: MarketCategory.animals, location: 'New Cairo',
        lat: 30.0311, lng: 31.4724,
        isNearby: true, distanceKm: 6.3,
        createdAt: now.subtract(const Duration(days: 1)),
        views: 230, favorites: 34,
      ),
      // ── REGULAR ───────────────────────────────────────
      MarketAd(
        id: 'ad_r1', sellerId: 'u6', sellerName: 'Nour Electronics',
        sellerPhone: '01256789012', sellerRating: 4.4,
        title: 'Samsung 65" 4K Smart TV',
        description: '2023 model, Neo QLED, with original box and remote. Perfect condition.',
        price: 35000, negotiable: false,
        category: MarketCategory.electronics, location: 'Dokki, Giza',
        lat: 30.0360, lng: 31.2127,
        createdAt: now.subtract(const Duration(days: 2)),
        views: 145, favorites: 19,
      ),
      MarketAd(
        id: 'ad_r2', sellerId: 'u7', sellerName: 'Mona Tarek',
        sellerPhone: '01367890123', sellerRating: 4.9,
        title: 'Yoga Instructor — Private Sessions',
        description: 'Certified yoga instructor, 8 years experience. Home visits or online. Flexible schedule.',
        price: 300, negotiable: false,
        category: MarketCategory.services, location: 'Maadi, Cairo',
        lat: 29.9602, lng: 31.2569,
        createdAt: now.subtract(const Duration(days: 3)),
        views: 78, favorites: 22,
      ),
      MarketAd(
        id: 'ad_r3', sellerId: 'u8', sellerName: 'Ali Sports',
        sellerPhone: '01478901234', sellerRating: 4.3,
        title: 'Adidas Football Kit — Size M',
        description: 'Original Adidas kit, worn once. Includes jersey, shorts and socks.',
        price: 1200, negotiable: true,
        category: MarketCategory.sports, location: '6th October, Giza',
        lat: 29.9460, lng: 30.9128,
        createdAt: now.subtract(const Duration(days: 4)),
        views: 43, favorites: 5,
      ),
    ];
  }
}
