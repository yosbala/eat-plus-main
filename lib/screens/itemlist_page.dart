import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/models/category.dart';
import 'package:eat_plus/models/item.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:eat_plus/widgets/product_card.dart';
import 'package:flutter/material.dart';

class ItemListPage extends StatefulWidget {
  final Category category;

  const ItemListPage(this.category, {super.key});

  @override
  State<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {
  late Future<List<Item>> _itemsFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _itemsFuture = _apiService.getProductByCatID(widget.category.name);
  }

  @override
  Widget build(BuildContext context) {
    var l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name ?? l10n.items),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<List<Item>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(context.l10n.connectionErrorMsg),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {
                      _itemsFuture = _apiService.getProductByCatID(
                        widget.category.name,
                      );
                    }),
                    child: Text(context.l10n.retryMsg),
                  ),
                ],
              ),
            );
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return Center(child: Text(l10n.noItemsFound));
          }

          return GridView.builder(
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Two items per row
              crossAxisSpacing: 12.0,
              mainAxisSpacing: 12.0,
              childAspectRatio:
                  0.65, // Adjust this ratio for card height vs width (e.g., 0.75 for taller cards)
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return buildProductCard(item);
            },
          );
        },
      ),
    );
  }
 
}
