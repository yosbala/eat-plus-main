import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/models/order_header.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/screens/home/order_details_page.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/material.dart';


class OrderHistoryPage extends StatefulWidget {
  final User user;

  const OrderHistoryPage({super.key,required this.user});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
   late Future<List<OrderHeader>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    ApiService apiService = ApiService();
    _ordersFuture = apiService.getOrdersByCustomerId(widget.user?.personId);
  }

  void _refreshOrders() {
    ApiService apiService = ApiService();
    setState(() {
      _ordersFuture = apiService.getOrdersByCustomerId(widget.user?.personId);
    });
  }

  String _formatCurrency(OrderHeader order) {
    return 'SAR ${(order.totalAmount ?? 0.0).toStringAsFixed(2)}';
  }

 Color _getStatusColor(String? status) {
  final loweredStatus = status?.toLowerCase();

  if (loweredStatus == context.l10n.statusPlaced) {
    return Colors.blue;
  } else if (loweredStatus == context.l10n.statusInProcess) {
    return Colors.orange;
  } else if (loweredStatus == context.l10n.statusDelivered) {
    return Colors.green;
  } else if (loweredStatus == context.l10n.statusCancelled) {
    return Colors.red;
  } else {
    return Colors.grey;
  }
}

  @override
  Widget build(BuildContext context) {
    var l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title:  Text(l10n.orderHistory),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        centerTitle: false,
      ),
      body: FutureBuilder<List<OrderHeader>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(l10n.failedLoadOrders, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  // ElevatedButton(
                  //   onPressed: () => setState(() => _ordersFuture = ()),
                  //   child: const Text('Retry'),
                  // ),
                ],
              ),
            );
          }

          final orders = snapshot.data!;
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(context.l10n.noOrdersYet, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(context.l10n.historyWillAppear, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            );
          }

          return RefreshIndicator(
          onRefresh: () async {
            _refreshOrders();
            await _ordersFuture;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey[200]!, width: 1),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      // onTap: () {
                      //   Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailsPage(orderHeader: order,user: widget.user,)));
                      // },
            
                       onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderDetailsPage(
                              orderHeader: order,
                              user: widget.user,
                            ),
                          ),
                        );
                        
                        // If the result is true, refresh the order list
                        if (result == true && mounted) {
                          _refreshOrders();
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // Order Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.displayId,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    (order.getFormattedDate(  l10n) ),
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(order.getUnifiedStatus(context.l10n)).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      order.getUnifiedStatus(context.l10n),
                                      style: TextStyle(
                                        color: _getStatusColor(order.getUnifiedStatus(context.l10n)),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Amount & Arrow
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _formatCurrency(order),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if(date == null){
      return "Invalid";
    }
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) return context.l10n.today;
    if (difference == 1) return context.l10n.yesterday;
    if (difference < 7) return context.l10n.daysAgo(difference);

    return '${date.day}/${date.month}/${date.year}';
  }
}