import 'dart:async';

import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/models/category.dart';
import 'package:eat_plus/models/item.dart';
import 'package:eat_plus/models/restaurant.dart';
import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/screens/home/orders_page.dart';
import 'package:eat_plus/screens/itemlist_page.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:eat_plus/utils/util_functions.dart';
import 'package:eat_plus/widgets/product_card.dart';
import 'package:flutter/material.dart';

class EssentialsPage extends StatelessWidget {
  const EssentialsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // SliverToBoxAdapter(child: _buildHeader(context)),
          const SliverToBoxAdapter(child: EssentialsBannerSection()),
          const SliverToBoxAdapter(child: EssentialsCategorySection()),
          const SliverToBoxAdapter(child: SuppliersSection()),
          const SliverToBoxAdapter(child: EssentialTopSellingSection()),
        ],
      ),
    );
  }

}

const List<String> _bannerImageUrls = [
  'assets/images/supplier_banner_1.jpg',
  'assets/images/supplier_banner_2.jpg',
];

class EssentialsBannerSection extends StatefulWidget {
  final List<String> bannerImageUrls = _bannerImageUrls;

  const EssentialsBannerSection({super.key});

  @override
  State<EssentialsBannerSection> createState() =>
      _EssentialsBannerSectionState();
}

class _EssentialsBannerSectionState extends State<EssentialsBannerSection> {
  late final PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _startAutoScroll();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_pageController.hasClients) return;

      final nextPage = (_currentPage + 1) % widget.bannerImageUrls.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),

        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemCount: widget.bannerImageUrls.length,
            itemBuilder: (context, index) {
              return _buildBannerItem(widget.bannerImageUrls[index], index);
            },
          ),
        ),
        const SizedBox(height: 10),
        _buildDotIndicator(),
      ],
    );
  }

  Widget _buildBannerItem(String imageUrl, int index) {
    return GestureDetector(
      onTap: () => debugPrintToConsole('Banner $index tapped!'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(imageUrl, fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildDotIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.bannerImageUrls.length, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: _currentPage == i ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: _currentPage == i
                ? const Color(0xFFF96D19)
                : Colors.grey.shade400,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class EssentialsCategorySection extends StatefulWidget {
  const EssentialsCategorySection({super.key});

  @override
  State<EssentialsCategorySection> createState() =>
      _EssentialsCategorySectionState();
}

class _EssentialsCategorySectionState extends State<EssentialsCategorySection> {
  List<Category> _categories = [];
  bool _isLoading = true;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final all = await _apiService.getCategories();
      if (mounted) {
        setState(() {
          _categories = all
              .where((c) => c.supplierId != null && c.supplierId! != 0)
              .toList();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_categories.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            context.l10n.categories,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              return _buildCategoryItem(category);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(Category category) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: SizedBox(
        width: 80,
        child: InkWell(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => ItemListPage(category))),
          borderRadius: BorderRadius.circular(40),
          child: Column(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: ClipOval(
                  child: Image.network(
                    category.cat_img ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.storefront,
                      size: 40,
                      color: Colors.grey,
                    ),
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                category.name ?? context.l10n.category,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SuppliersSection extends StatefulWidget {
  const SuppliersSection({super.key});

  @override
  State<SuppliersSection> createState() => _SuppliersSectionState();
}

class _SuppliersSectionState extends State<SuppliersSection> {
  final ApiService _apiService = ApiService();
  List<Restaurant> _suppliers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    try {
      final all = await _apiService.getAllRestaurants();
      if (mounted) {
        setState(() {
          _suppliers = all.where((r) {
            final type = r.cuisineType?.toLowerCase().trim();
            return r.availability == 1 && r.deleted == 0 && type == 'supplier';
          }).toList();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_suppliers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            context.l10n.noSuppliersAvailable,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 8),
            child: Text(
              context.l10n.suppliers,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _suppliers.length,
            itemBuilder: (context, index) {
              return _buildSupplierCard(context, _suppliers[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierCard(BuildContext context, Restaurant supplier) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RestaurantMenuPage(restaurant: supplier),
        ),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFF26C11).withOpacity(0.25),
                  ),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  size: 36,
                  color: Color(0xFFF26C11),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      supplier.restaurantName ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            supplier.location ?? '',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFF26C11).withOpacity(0.4),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF26C11),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      context.l10n.supplierLabel,
                      style: const TextStyle(
                        color: Color(0xFFF26C11),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  
}


class EssentialTopSellingSection extends StatefulWidget {
  const EssentialTopSellingSection({super.key});

  @override
  State<EssentialTopSellingSection> createState() => _EssentialTopSellingSectionState();
}

class _EssentialTopSellingSectionState extends State<EssentialTopSellingSection> {
  List<Item> _items = [];
  bool _isLoading = true;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadTopSellingItems();
  }

  Future<void> _loadTopSellingItems() async {
    try {
      final List<Item> fetchedItems = await _apiService.getTopSellingItems();
         final filteredItems = fetchedItems.where((item) {
        return item.supplierId != null && item.supplierId != 0;
      }).toList();

      if (mounted) {
        setState(() {
          _items = filteredItems;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _items = [];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return const SizedBox(
        height: 200, // Adjusted height for a better loading state
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(l10n.errorServer),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Padding(
            padding: EdgeInsets.only(bottom: 12.0, top: 8.0),
            child: Text(
              context.l10n.topSelling,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
          ),

          GridView.builder(
            shrinkWrap: true,
            physics:
                const NeverScrollableScrollPhysics(), // Disables internal scrolling
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Two items per row
              crossAxisSpacing: 12.0,
              mainAxisSpacing: 12.0,
              childAspectRatio:
                  0.65, // Adjust this ratio for card height vs width (e.g., 0.75 for taller cards)
            ),
            itemBuilder: (context, index) {
              final item = _items[index];
              return buildProductCard(item);
            },
          ),
        ],
      ),
    );
  }
}
