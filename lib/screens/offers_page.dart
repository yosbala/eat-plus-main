import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/models/item.dart';
import 'package:eat_plus/utils/cart_globals.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/material.dart';

/// Settings tab: logout + simple actions


class OffersPage extends StatefulWidget {
  const OffersPage({super.key});

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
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
      final fetchedCategories = await _apiService.getTopSellingItems();
      if (mounted) {
        setState(() {
          _items = fetchedCategories;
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
    if (_isLoading) {
      return const SizedBox(
        height: 200, // Adjusted height for a better loading state
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_items.isEmpty) {
      return  Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(context.l10n.errorServer),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
           Padding(
            padding: EdgeInsets.only(bottom: 12.0, top: 8.0),
            child: Text(
              context.l10n.offers,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
          ),
          
          GridView.builder(
            shrinkWrap: true, 
            physics: const NeverScrollableScrollPhysics(), // Disables internal scrolling
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Two items per row
              crossAxisSpacing: 12.0,
              mainAxisSpacing: 12.0,
              childAspectRatio: 0.65, // Adjust this ratio for card height vs width (e.g., 0.75 for taller cards)
            ),
            itemBuilder: (context, index) {
              final item = _items[index];
              return _buildProductCard(item);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Item item) {
    final currencySymbol = 'SAR';

    final displayPrice = item.discountPrice != null && item.discountPrice! < item.productPrice!
        ? item.discountPrice
        : item.productPrice;
    
    final hasDiscount = item.discountPrice != null && item.discountPrice! < item.productPrice!;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias, // Ensures content respects the border radius
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Image and Discount Badge
          Expanded(
            flex: 4,
            child: Stack(
              alignment: Alignment.topLeft,
              children: [
                // Product Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16), 
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.grey[100], // fallback background
                      child: item.productPicture != null && item.productPicture!.isNotEmpty
                          ? Image.network(
                              item.productPicture!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.broken_image, size: 40, color: Colors.grey),
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                              },
                            )
                          : const Icon(Icons.fastfood, size: 50, color: Colors.grey),
                     ),
                  ),
                // Discount Badge (Top Left Corner)
                if (hasDiscount && item.discount != null && item.discount! > 0)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${item.discount!.toStringAsFixed(0)}% OFF',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),


              ],
            ),
          ),
    
          // 2. Product Details
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                        mainAxisAlignment: MainAxisAlignment.end, 
                        children: [
                            _buildRatingStars(item.productRating ?? 0.0),
                        ],
                    ),

                  // Product Name
                  SizedBox(
                  height: 36, 
                  child: Text(
                    item.productName ?? 'Product Name',
                    maxLines: 2,
                    overflow: TextOverflow.clip,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 77, 77, 77),
                      fontSize: 12,
                      height: 1.2, 
                    ),
                    strutStyle: const StrutStyle(
                      fontSize: 12,
                      height: 1.2,
                      forceStrutHeight: true, 
                    ),
                  ),
                ),
    
                  // Rating and Add Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Current/Discounted Price
                          Text(
                            '${displayPrice?.toStringAsFixed(1)} $currencySymbol',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: hasDiscount ? Colors.red.shade700 : Colors.green.shade700,
                            ),
                          ),
                          // Original Price (Strikethrough)
                          // if (hasDiscount)
                          //   Text(
                          //     '${item.productPrice?.toStringAsFixed(1)} $currencySymbol',
                          //     style: const TextStyle(
                          //       decoration: TextDecoration.lineThrough,
                          //       color: Colors.grey,
                          //       fontSize: 10,
                          //     ),
                          //   ),
                        ],
                      ),

                        SizedBox(
                          width: 70,
                          height: 30,
                          child: ValueListenableBuilder(
                            valueListenable: CartGlobals.cart,
                            builder: (context, selectedProductList, child) {
                                final bool isAdded = selectedProductList
                                  .any((e) => e.item.id == item.id);
                                final int itemCount = selectedProductList
                                  .where((e) => e.item.id == item.id)
                                  .length;
                              return AnimatedSwitcher(
                                duration: const Duration(milliseconds: 400),
                                transitionBuilder: (child, animation) {
                                  return ScaleTransition(
                                    scale: animation,
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  );
                                },
                                child: !isAdded
                                    ? ElevatedButton(
                                        key: const ValueKey('add_button'),
                                        onPressed: () {
                                          final List<SelectedProduct> current = CartGlobals.cart.value;
                                          CartGlobals.cart.value = [...current, SelectedProduct("1", item, "", true)];
                              
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(current.isEmpty ? context.l10n.addedToCart : context.l10n.addedToCart), duration: Duration(seconds:1)),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.orange,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(70, 30),
                                        ),
                                        child:  Text(
                                          context.l10n.add,
                                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                        ),
                                  )
                                  : Container(
                                        key: const ValueKey('quantity_controls'),
                                        width: 70,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.orange.shade700, width: 1.5),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          children: [
                                            // Minus
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () {
                                                  final current = CartGlobals.cart.value;
                                                  final idx = current.indexWhere((e) => e.item.id == item.id);
                                                  if (idx != -1) {
                                                    final newList = List<SelectedProduct>.from(current)..removeAt(idx);
                                                    CartGlobals.cart.value = newList;
                                                  }
                                                },
                                                child: const Icon(Icons.remove, size: 16, color: Colors.orange),
                                              ),
                                            ),
                                            // Count
                                            Container(
                                              width: 24,
                                              alignment: Alignment.center,
                                              child: Text(
                                                '$itemCount',
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                              ),
                                            ),
                                            // Plus
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () {
                                                   CartGlobals.cart.value = [...CartGlobals.cart.value, SelectedProduct("1", item, "", true)];
                                                },
                                                child: const Icon(Icons.add, size: 16, color: Colors.orange),
                                              ),
                                            ),
                                          ],
                                        ),
                                   ),
                              );
                            }
                          ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

Widget _buildRatingStars(double rating) {
  const Color backgroundColor = Color.fromARGB(255, 225, 244, 227); 
  const Color foregroundColor = Color(0xFF4CAF50); 

  return Container(
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16.0), 
    ),
    padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
    
    child: Row(
      mainAxisSize: MainAxisSize.min, 
      
      children: [
        const SizedBox(width: 2.0), 
        Icon(
          Icons.star,
          color: foregroundColor, 
          size: 12,
        ),
         Text(
          rating.toStringAsFixed(1), 
          style: TextStyle(
            fontSize: 12.0, 
            color: foregroundColor, 
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
      
    ),
  );
}

}

