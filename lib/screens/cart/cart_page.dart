import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/models/item.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/screens/auth/login_screen.dart';
import 'package:eat_plus/screens/cart/checkout_page.dart';
import 'package:eat_plus/utils/cart_globals.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/material.dart';

class CartPage extends StatefulWidget {
  final User? user;
  const CartPage(this.user, {super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final ApiService _apiService = ApiService();
  bool _checkingOrder = false;

  @override
  Widget build(BuildContext context) {
    var l10n = AppLocalizations.of(context)!;

    return ValueListenableBuilder<List<SelectedProduct>>(
      valueListenable: CartGlobals.cart,
      builder: (context, list, child) {
        final Map<String, List<SelectedProduct>> grouped =
            <String, List<SelectedProduct>>{};
        for (var e in list) {
          grouped.putIfAbsent(e.item.id.toString(), () => []).add(e);
        }
        final double total = list.fold(
          0.0,
          (s, e) => s + (e.item.productPrice ?? 0.0),
        );

        final double totalItemsPrice = list.fold(
          0.0,
          (s, e) => s + (e.item.productPrice ?? 0.0),
        );
        final double vat = totalItemsPrice * 0.15; // 15% VAT
        final double payableAmount = totalItemsPrice + vat;

        if (grouped.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.shoppingCart)),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.cartEmpty, style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.continueShopping),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.shoppingCart),
            actions: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    l10n.itemCount(list.length),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: grouped.length + 4,
            itemBuilder: (context, index) {
              final isListItem = index < grouped.length;

              if (isListItem) {
                final List<SelectedProduct> entries = grouped.values.elementAt(
                  index,
                );
                final Item item = entries.first.item;
                final quantity = entries.length;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: item.productPicture != null
                          ? Image.network(
                              item.productPicture!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.fastfood),
                    ),
                    title: Text(
                      item.productName ?? l10n.unknown,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${(item.productPrice ?? 0.0).toStringAsFixed(2)} × $quantity',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Minus button logic
                        IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            final current = List<SelectedProduct>.from(list);
                            final idx = current.indexWhere(
                              (e) => e.item.id == item.id,
                            );
                            if (idx != -1) {
                              current.removeAt(idx);
                              CartGlobals.cart.value = current;
                            }
                          },
                        ),
                        // Quantity display
                        Container(
                          width: 32,
                          alignment: Alignment.center,
                          child: Text(
                            '$quantity',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        // Plus button logic
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: Colors.green,
                          ),
                          onPressed: () {
                            CartGlobals.cart.value = [
                              ...list,
                              SelectedProduct(
                                item.id.toString(),
                                item,
                                "",
                                true,
                              ),
                            ];
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }

              final summaryIndex = index - grouped.length;

              // Total
              if (summaryIndex == 0) {
                return Padding(
                  padding: EdgeInsets.only(
                    top: 16,
                    bottom: 4,
                    left: 4,
                    right: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.totalItemsPrice,
                        style: TextStyle(fontSize: 16),
                      ),
                      Text(
                        '${totalItemsPrice.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              //Delivery Fee
              // VAT
              if (summaryIndex == 1) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('VAT (15%)', style: TextStyle(fontSize: 16)),
                      Text(
                        vat.toStringAsFixed(2),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              // Payable Amount
              if (summaryIndex == 2) {
                return Padding(
                  padding: const EdgeInsets.only(
                    top: 8,
                    bottom: 24,
                    left: 4,
                    right: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.payableAmount,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${payableAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Checkout
              if (summaryIndex == 3) {
                return Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: ElevatedButton(
                    onPressed: _checkingOrder
                        ? null
                        : () => _handleCheckout(
                            payableAmount: payableAmount,
                            list: list,
                          ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.orange,
                    ),
                    child: _checkingOrder
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.proceedToCheckout,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                  ),
                );
              }

              // Fallback widget (shouldn't be reached if logic is correct)
              return const SizedBox.shrink();
            },
          ),
        );
      },
    );
  }

  bool get _isAuthenticated => widget.user != null;

  void _showLoginPrompt() {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          title: Text(context.l10n.loginToCheckout),
          content: Text(context.l10n.mustLoginBeforeCheckout),
          actions: [
            TextButton(
              child: Text(context.l10n.continueAsBrowse),
              onPressed: () => Navigator.pop(ctx),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              child: Text(context.l10n.loginNow),
              onPressed: () {
                Navigator.pop(ctx);
                _navigateToLogin();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _navigateToLogin() async {
    final loggedInUser = await Navigator.push<User?>(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );

    if (loggedInUser != null && mounted) {
      Navigator.pop(context, loggedInUser);
    }
  }

  Future<void> _handleCheckout({
    required double payableAmount,
    required List<SelectedProduct> list,
  }) async {
    // Gate checkout behind authentication
    if (!_isAuthenticated) {
      _showLoginPrompt();
      return;
    }
    if (widget.user == null) return;

    setState(() => _checkingOrder = true);

    final result = await _apiService.getCurrentOrderByCustomerId(
      widget.user!.personId,
    );

    setState(() => _checkingOrder = false);

    final salesID = result?['SalesId'];
    if (salesID != 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.cannotPlaceOrderMsg)));
      return;
    }
    // TEMP: allow checkout for all cases
    // Later you will block based on Orderstatus

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutPage(
          user: widget.user,
          totalAmount: payableAmount,
          selectedProductList: list,
        ),
      ),
    );
  }
}
