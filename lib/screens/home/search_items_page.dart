import 'dart:async';
import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/utils/constants.dart';
import 'package:eat_plus/models/item.dart';
import 'package:eat_plus/models/restaurant.dart';
import 'package:eat_plus/screens/home/orders_page.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:eat_plus/widgets/product_card.dart';
import 'package:flutter/material.dart';

class SearchItemsPage extends StatefulWidget {
  const SearchItemsPage({super.key});

  @override
  State<SearchItemsPage> createState() => _SearchItemsPageState();
}

class _SearchItemsPageState extends State<SearchItemsPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ApiService _apiService = ApiService();

  List<Restaurant> _allRestaurants = [];
  bool _restaurantsLoaded = false;

  List<Restaurant> _restaurantResults = [];
  List<Item> _itemResults = [];

  bool _isLoading = false;
  bool _hasSearched = false;

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
    _searchController.addListener(_onSearchChanged);
    _loadRestaurantsIfNeeded();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final query = _searchController.text.trim();
      if (query.isEmpty) {
        setState(() {
          _restaurantResults = [];
          _itemResults = [];
          _hasSearched = false;
        });
        return;
      }
      _performSearch(query);
    });
  }

  Future<void> _loadRestaurantsIfNeeded() async {
    if (_restaurantsLoaded) return;
    final restaurants = await _apiService.getAllRestaurants();
    _allRestaurants = restaurants;
    _restaurantsLoaded = true;
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      // Fire both searches concurrently
      final results = await Future.wait([
        _apiService.searchByCategory(query),
        _apiService.searchByProduct(query),
      ]);

      final categoryItems = results[0];
      final productItems = results[1];

      // Merge and deduplicate by item id
      final seenIds = <int>{};
      final mergedItems = <Item>[];
      for (final item in [...categoryItems, ...productItems]) {
        if (item.id != null && seenIds.add(item.id!)) {
          mergedItems.add(item);
        }
      }

      // Filter items with valid images
      final filteredItems = mergedItems.where((item) {
        final image = item.productPicture;
        return image != null &&
            image.isNotEmpty &&
            image != ApiConstants.noImageUrl;
      }).toList();

      // Filter restaurants locally
      final lowerQuery = query.toLowerCase();
      final restaurantResults = _allRestaurants
          .where((r) => (r.restaurantName ?? '').toLowerCase().contains(lowerQuery))
          .toList();

      if (mounted) {
        setState(() {
          _restaurantResults = restaurantResults;
          _itemResults = filteredItems;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.searchFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          style: const TextStyle(color: Colors.black87),
          decoration: InputDecoration(
            hintText: context.l10n.searchHint,
            border: InputBorder.none,
            hintStyle: const TextStyle(color: Colors.grey),
          ),
          autofocus: true,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: _searchController.clear,
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_hasSearched || _searchController.text.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              context.l10n.searchInitialText,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final hasRestaurants = _restaurantResults.isNotEmpty;
    final hasItems = _itemResults.isNotEmpty;

    if (!hasRestaurants && !hasItems) {
      return Center(
        child: Text(
          context.l10n.noResultsFound,
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        if (hasRestaurants) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Text(
                context.l10n.restaurantLabel,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildRestaurantCard(_restaurantResults[index]),
              childCount: _restaurantResults.length,
            ),
          ),
        ],
        if (hasItems) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
              child: Text(
                context.l10n.searchSectionProducts,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => buildProductCard(_itemResults[index]),
                childCount: _itemResults.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.65,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRestaurantCard(Restaurant restaurant) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.restaurant),
        title: Text(restaurant.restaurantName ?? ''),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RestaurantMenuPage(restaurant: restaurant),
            ),
          );
        },
      ),
    );
  }
}