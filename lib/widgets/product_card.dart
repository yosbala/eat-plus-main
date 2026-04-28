import 'package:eat_plus/models/item.dart';
import 'package:eat_plus/utils/cart_globals.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/material.dart';
import 'package:eat_plus/widgets/rating_stars.dart';

Widget buildProductCard(Item item) {
  final currencySymbol = 'SAR';

  final productPrice = item.productPrice ?? 0.0;
  final discountPrice = item.discountPrice;

  final displayPrice = discountPrice != null && discountPrice < productPrice
      ? discountPrice
      : productPrice;
  final hasDiscount = discountPrice != null && discountPrice < productPrice;

  return Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                  child:
                      item.productPicture != null &&
                          item.productPicture!.isNotEmpty
                      ? Image.network(
                          item.productPicture!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.broken_image,
                                size: 40,
                                color: Colors.grey,
                              ),
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            );
                          },
                        )
                      : const Icon(
                          Icons.fastfood,
                          size: 50,
                          color: Colors.grey,
                        ),
                ),
              ),
              // Discount Badge (Top Left Corner)
              if (hasDiscount && item.discount != null && item.discount! > 0)
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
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
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Rating row
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [buildRatingStars(item.productRating ?? 0.0)],
                ),

                // Product Name
                SizedBox(
                  height: 36,
                  child: Text(
                    item.productName ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

                // Restaurant name + category (only if at least one is non-null)
                if ((item.restaurantName != null &&
                        item.restaurantName!.isNotEmpty) ||
                    (item.categoryName != null &&
                        item.categoryName!.isNotEmpty))
                  Row(
                    children: [
                      if (item.restaurantName != null &&
                          item.restaurantName!.isNotEmpty) ...[
                        const Icon(
                          Icons.store_rounded,
                          size: 10,
                          color: Color(0xFFF96D19),
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            item.restaurantName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      if (item.restaurantName != null &&
                          item.restaurantName!.isNotEmpty &&
                          item.categoryName != null &&
                          item.categoryName!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            '·',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      if (item.categoryName != null &&
                          item.categoryName!.isNotEmpty)
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0E6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              item.categoryName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9,
                                color: Color(0xFFF96D19),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                const Spacer(),

                // Price + Add/Quantity controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Flexible(
                    //   child: Row(
                    //     crossAxisAlignment: CrossAxisAlignment.start,
                    //     children: [
                    //       Text(
                    //         '${displayPrice?.toStringAsFixed(2)} $currencySymbol',
                    //         overflow: TextOverflow.ellipsis, // add this
                    //         style: TextStyle(
                    //           fontSize: 11,
                    //           fontWeight: FontWeight.w900,
                    //           color: hasDiscount
                    //               ? Colors.red.shade700
                    //               : Colors.green.shade700,
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    Expanded(
                      child: Text(
                        '${displayPrice?.toStringAsFixed(2)} $currencySymbol',
                        overflow: TextOverflow.ellipsis, // add this
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: hasDiscount
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                        ),
                      ),
                    ),

                    SizedBox(
                      width: 70,
                      height: 30,
                      child: ValueListenableBuilder(
                        valueListenable: CartGlobals.cart,
                        builder: (context, selectedProductList, child) {
                          final bool isAdded = selectedProductList.any(
                            (e) =>
                                e.item.id == item.id &&
                                e.item.restaurantId == item.restaurantId,
                          );
                          final int itemCount = selectedProductList
                              .where(
                                (e) =>
                                    e.item.id == item.id &&
                                    e.item.restaurantId == item.restaurantId,
                              )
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
                                      final List<SelectedProduct> current =
                                          CartGlobals.cart.value;
                                      if (current.isNotEmpty) {
                                        final cartRestaurantId =
                                            current.first.item.restaurantId;
                                        if (cartRestaurantId !=
                                            item.restaurantId) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                context
                                                    .l10n
                                                    .onlyOneRestaurantAllowed,
                                              ),
                                              duration: const Duration(
                                                seconds: 2,
                                              ),
                                            ),
                                          );
                                          return;
                                        }
                                      }
                                      CartGlobals.cart.value = [
                                        ...current,
                                        SelectedProduct("1", item, "", true),
                                      ];
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            context.l10n.addedToCart,
                                          ),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(60, 25),
                                    ),
                                    child: Text(
                                      context.l10n.add,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                : Container(
                                    key: const ValueKey('quantity_controls'),
                                    width: 70,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.orange.shade700,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              final current =
                                                  CartGlobals.cart.value;
                                              final idx = current.indexWhere(
                                                (e) =>
                                                    e.item.id == item.id &&
                                                    e.item.restaurantId ==
                                                        item.restaurantId,
                                              );
                                              if (idx != -1) {
                                                final newList =
                                                    List<SelectedProduct>.from(
                                                      current,
                                                    )..removeAt(idx);
                                                CartGlobals.cart.value =
                                                    newList;
                                              }
                                            },
                                            child: const Icon(
                                              Icons.remove,
                                              size: 16,
                                              color: Colors.orange,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          width: 24,
                                          alignment: Alignment.center,
                                          child: Text(
                                            '$itemCount',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              final current =
                                                  CartGlobals.cart.value;
                                              if (current.isNotEmpty) {
                                                final cartRestaurantId = current
                                                    .first
                                                    .item
                                                    .restaurantId;
                                                if (cartRestaurantId !=
                                                    item.restaurantId) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        context
                                                            .l10n
                                                            .onlyOneRestaurantAllowed,
                                                      ),
                                                      duration: const Duration(
                                                        seconds: 2,
                                                      ),
                                                    ),
                                                  );
                                                  return;
                                                }
                                              }
                                              CartGlobals.cart.value = [
                                                ...CartGlobals.cart.value,
                                                SelectedProduct(
                                                  "1",
                                                  item,
                                                  "",
                                                  true,
                                                ),
                                              ];
                                            },
                                            child: const Icon(
                                              Icons.add,
                                              size: 16,
                                              color: Colors.orange,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          );
                        },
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

bool canAddItemToCart(Item item) {
  final cart = CartGlobals.cart.value;
  return cart.isEmpty || cart.first.item.restaurantId == item.restaurantId;
}
