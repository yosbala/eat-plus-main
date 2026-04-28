import 'dart:async';
import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/models/order_header.dart';
import 'package:eat_plus/models/order_view_model.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/screens/cart/cart_page.dart';
import 'package:eat_plus/screens/home/feedback_bottom_sheet.dart';
import 'package:eat_plus/screens/home/invoice_page.dart';
import 'package:eat_plus/screens/map/rider_map_screen.dart';
import 'package:eat_plus/utils/cart_globals.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderDetailsPage extends StatefulWidget {
  final OrderHeader orderHeader;
  final User user;
  const OrderDetailsPage({
    super.key,
    required this.orderHeader,
    required this.user,
  });

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  int? selectedChefId;
  String? selectedChefName;
  List<Map<String, dynamic>> chefs = [];
  bool isLoadingChefs = false;
  Timer? _cancelTimer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _initCancelTimer();
  }

  @override
  Widget build(BuildContext context) {
    var l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final order = widget.orderHeader;
    final List<String> parts = order.receiverDetails!
        .replaceAll(RegExp(r'\w+:'), '')
        .split('/');
    final String name = parts[0];
    final String number = parts[1];

    String? riderId;
    String? riderName;
    String? riderPhone;

    final raw = order.riderDetails;

    if (raw != null && raw.contains('/')) {
      final parts = raw.split('/');

      if (parts.length >= 3) {
        riderId = parts[0].split(':').last;
        riderName = parts[1].split(':').last;
        riderPhone = parts[2].split(':').last;
      }
    }

    final subtotal = order.totalWithoutVAT ?? 0.0;
    final vat = order.totalVAT ?? 0.0;
    final totalWithVat = order.totalAmount ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(l10n.orderDetails),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            icon: Icon(Icons.refresh),
          ),
        ],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact Details
            _buildSectionCard(
              title: l10n.receiverDetails,
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      //order.receiverDetails
                      "${name}",
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${number}" ?? widget.user.email!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Order Details
            _buildSectionCard(
              title: l10n.orderDetails,
              child: Column(
                children: [
                  _buildInfoRow(l10n.orderId, order.displayId),
                  _buildInfoRow(
                    l10n.orderStatus,
                    order.getUnifiedStatus(context.l10n),
                    isStatus: true,
                  ),
                  // if (order.getPreparationStatus(context.l10n) != null)
                  // _buildInfoRow(
                  //   l10n.preparationStatus,
                  //   order.getPreparationStatus(context.l10n)!,
                  //   isStatus: true,
                  // ),
                  _buildInfoRow(l10n.otp, '#${order.otp?.toString() ?? 'N/A'}'),
                  // _buildInfoRow('Delivery', 'Same Day'),
                  _buildInfoRow(l10n.orderedAt, order.orderDate ?? 'N/A'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            //DONT SHOW CANCEL BUTTON WHEN ORDER IS COMPLETED PREPARATION AND TIMER IS PASSED 2 MIN
            if (_remainingSeconds > 0 &&
                order.orderStatus != 2 &&
                order.orderStatus != 3 &&
                order.orderStatus != 4)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    final confirm = await _showCancelConfirmationDialog();
                    if (!confirm) return;

                    final apiService = ApiService();
                    final message = await apiService.cancelOrder(
                      saleId: widget.orderHeader.id!,
                      createdBy: widget.user.userid!,
                      reason: "User cancelled ",
                    );

                    if (!mounted) return;

                    if (message != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.orderCancelledMsg),
                          backgroundColor: Colors.green,
                        ),
                      );

                      Navigator.pop(context, true);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.cancelFailedMsg),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    '${l10n.cancelOrderBtn} (${formatTime(_remainingSeconds)})',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

            // Tracking/Delivery  section
            if (order.orderStatus == 3) ...[
              const SizedBox(height: 16),
              _buildSectionCard(
                title: l10n.liveTracking,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (riderId != null &&
                        riderName != null &&
                        riderPhone != null) ...[
                      _buildInfoRow(
                        l10n.riderName,
                        riderName,
                        valueColor: Colors.green,
                      ),
                      _buildInfoRow(
                        l10n.contact,
                        riderPhone,
                        valueColor: Colors.green,
                        phoneNumber: riderPhone,
                      ),
                      const SizedBox(height: 12),
                    ],

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RiderMapScreen(
                                orderHeader: order,
                                user: widget.user,
                                riderID: riderId,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.location_on,
                          color: Colors.white,
                        ),
                        label: Text(
                          l10n.trackRiderLocation,
                          style: const TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ] else if (order.orderStatus == 4) ...[
              _buildSectionCard(
                title: l10n.orderStatus,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.orderDeliveredMsg,
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              //REORDER , INVOICE , FEEDBACk
              Row(
                children: [
                  // REORDER
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _reorder(order),
                      icon: const Icon(Icons.replay, size: 18),
                      label: Text(
                        l10n.orderAgain,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 8,
                        ),
                        foregroundColor: theme.colorScheme.primary,
                        side: BorderSide(
                          color: theme.colorScheme.primary.withOpacity(0.5),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Invoice Button
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InvoicePage(saleId: order.id!),
                          ),
                        );
                      },
                      icon: const Icon(Icons.receipt_long, size: 18),
                      label: Text(
                        l10n.viewInvoice,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 8,
                        ),
                        foregroundColor: theme.colorScheme.primary,
                        side: BorderSide(
                          color: theme.colorScheme.primary.withOpacity(0.5),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Feedback Button
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showFeedbackDialog,
                      icon: const Icon(Icons.rate_review, size: 18),
                      label: Text(
                        order.isFeedBackDone ?? false
                            ? l10n.editFeedback
                            : l10n.provideFeedback,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 8,
                        ),
                        foregroundColor: theme.colorScheme.primary,
                        side: BorderSide(
                          color: theme.colorScheme.primary.withOpacity(0.5),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Feedback Already Provided Badge
              if (order.isFeedBackDone ?? false)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green, width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.feedbackAlreadyProvided,
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 16),

            //  "Name:Syed Mansoor/Contact:9876000000"
            if (order.chefDetails != null &&
                order.chefDetails!.contains('Name:') &&
                order.chefDetails!.contains('Contact:'))
              _buildSectionCard(
                title: l10n.chefDetails,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow(
                      l10n.chefName,
                      order.chefDetails!
                          .split('Name:')[1]
                          .split('/Contact:')[0]
                          .trim(),
                      valueColor: Colors.green,
                    ),

                    _buildInfoRow(
                      l10n.contact,
                      order.chefDetails!.split('Contact:')[1].trim(),
                      valueColor: Colors.green,
                      phoneNumber:
                          '${order.chefDetails!.split('Contact:')[1].trim()}',
                    ),
                    const SizedBox(height: 12),

                    if (false)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _showChefSelectionDialog(),
                          icon: const Icon(Icons.swap_horiz, size: 18),
                          label: Text(l10n.changeChef),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange,
                            side: const BorderSide(color: Colors.orange),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            _buildSectionCard(
              title: l10n.paymentDetails,
              child: _buildInfoRow(
                l10n.cashOnDelivery,
                null,
                valueColor: Colors.green,
              ),
            ),
            const SizedBox(height: 24),

            // Items List
            _buildSectionCard(
              title: l10n.items,
              child: Column(
                children: [
                  // Table Header
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            l10n.sNo,
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                        Expanded(
                          flex: 5,
                          child: Text(
                            l10n.itemName,
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            l10n.qty,
                            style: theme.textTheme.labelMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            l10n.total,
                            style: theme.textTheme.labelMedium,
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Item Rows
                  ...?order.itemLists?.asMap().entries.map((entry) {
                        final index = entry.key + 1;
                        final item = entry.value;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  '$index',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                              Expanded(
                                flex: 5,
                                child: Text(
                                  item.iName ?? 'Unknown Item',
                                  style: theme.textTheme.bodyMedium,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  '${item.quantity ?? 0.0}',
                                  style: theme.textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'SAR ${item.totalAmount?.toString() ?? '0.00'}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList() ??
                      [Text(l10n.noItemsFound)],

                  const Divider(height: 32),

                  Column(
                    children: [
                      // Subtotal (before VAT)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(l10n.subtotal),
                          Text('SAR ${subtotal.toStringAsFixed(2)}'),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // VAT
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(l10n.vat),
                          Text('SAR ${vat.toStringAsFixed(2)}'),
                        ],
                      ),
                      const Divider(height: 24),

                      // Total with VAT
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.total,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'SAR ${totalWithVat.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[300]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  void _reorder(OrderHeader order) {
    final items = order.itemLists;
    if (items == null || items.isEmpty) return;

    // Build SelectedProduct list from the order's ItemList
    final List<SelectedProduct> reorderItems = [];

    for (final itemList in items) {
      final item = ItemList.itemListToItem(itemList); // your mapper from Step 1

      // Add once per quantit y (matching how CartPage counts them)
      final qty = (itemList.quantity ?? 1.0).toInt();
      for (int i = 0; i < qty; i++) {
        reorderItems.add(SelectedProduct(item.id.toString(), item, '', true));
      }
    }

    // Replace cart (or append — your call)
    CartGlobals.cart.value = reorderItems;

    // Clears everything (order details, order history) and pushes cart
    // so back from cart = home
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => CartPage(widget.user)),
      (route) => route.isFirst, // keep only the root/home route
    );
  }

  Widget _buildInfoRow(
    String label,
    String? value, {
    bool isStatus = false,
    Color? valueColor,
    String? phoneNumber,
  }) {
    final theme = Theme.of(context);

    void _launchVideoCall(String phone) async {
      final whatsappUrl = Uri.parse("https://wa.me/$phone");
      final telegramUrl = Uri.parse("tg://resolve?phone=$phone");
      final phoneTel = Uri.parse("tel:$phone");

      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl);
      } else if (await canLaunchUrl(telegramUrl)) {
        await launchUrl(telegramUrl);
      } else {
        if (await canLaunchUrl(phoneTel)) {
          await launchUrl(phoneTel);
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.noAppAvailable)));
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey[700],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value ?? '',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isStatus ? FontWeight.w600 : FontWeight.w500,
                  color: isStatus
                      ? _getStatusColor(value)
                      : (valueColor ?? theme.textTheme.bodyMedium?.color),
                ),
              ),
              if (phoneNumber != null && phoneNumber.isNotEmpty) ...[
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.videocam, color: Colors.green),
                  tooltip: context.l10n.videoCall,
                  onPressed: () => _launchVideoCall(phoneNumber),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => FeedbackBottomSheet(
        orderHeader: widget.orderHeader,
        user: widget.user,
        onFeedbackSubmitted: () {
          Navigator.pop(context);
          setState(() {
            // This will rebuild the widget with updated feedback status
          });
          Navigator.pop(context, true);
        },
      ),
    );
  }

  // Chef Selection Dialog
  Future<void> _showChefSelectionDialog() async {
    if (chefs.isEmpty) {
      setState(() => isLoadingChefs = true);
      try {
        final apiService = ApiService();
        final data = await apiService.getActiveChefs();

        setState(() {
          chefs = data;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.failedLoadChefs)));
        }
      } finally {
        if (mounted) {
          setState(() => isLoadingChefs = false);
        }
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.selectChef),
        content: SizedBox(
          width: double.maxFinite,
          child: isLoadingChefs
              ? const Center(child: CircularProgressIndicator())
              : chefs.isEmpty
              ? Text(context.l10n.noChefs)
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: chefs.length,
                  itemBuilder: (context, index) {
                    final chef = chefs[index];
                    final chefRating =
                        chef['Rating']?.toStringAsFixed(1) ?? 'N/A';

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.orange.shade100,
                        child: Text(
                          chef['Name'].toString().isNotEmpty
                              ? chef['Name'][0].toUpperCase()
                              : '?',
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                      title: Text(chef['Name']),
                      subtitle: Row(
                        children: [
                          Text(chef['Mobile']),
                          const SizedBox(width: 8),
                          if (chef['Rating'] != null)
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 16.0,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  chefRating,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      trailing: selectedChefId == chef['ChefID']
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                      onTap: () {
                        setState(() {
                          selectedChefId = chef['ChefID'];
                          selectedChefName = chef['Name'];
                        });
                        Navigator.pop(ctx);
                        _updateChef();
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
        ],
      ),
    );
  }

  Future<void> _updateChef() async {
    if (selectedChefId == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    try {
      final apiService = ApiService();

      final success = await apiService.changeChef(
        saleId: widget.orderHeader.id!,
        chefId: selectedChefId!,
      );

      if (mounted) Navigator.of(context).pop();

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.l10n.chefUpdatedSuccess(selectedChefName ?? ""),
              ),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.of(context).pop(true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.failedUpdateChef),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.connectionErrorMsg),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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

  void _initCancelTimer() {
    final status = widget.orderHeader.orderStatus;

    if (status == 0 || status == 4) return;

    final orderDateStr = widget.orderHeader.orderDate;
    if (orderDateStr == null) return;

    try {
      final format = DateFormat('yyyy-MM-dd h:mm:ss a');
      final orderDateUtc = format.parseUtc(orderDateStr);
      final nowUtc = DateTime.now().toUtc();
      final diffSeconds = nowUtc.difference(orderDateUtc).inSeconds;
      final remaining = 120 - diffSeconds;
      if (remaining <= 0) {
        setState(() => _remainingSeconds = 0);
        return;
      }

      _remainingSeconds = remaining;

      _cancelTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds <= 1) {
          timer.cancel();
          setState(() => _remainingSeconds = 0);
        } else {
          setState(() => _remainingSeconds--);
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _cancelTimer?.cancel();
    super.dispose();
  }

  String formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<bool> _showCancelConfirmationDialog() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: Text(context.l10n.cancelOrderBtn),
            content: Text(context.l10n.cancelConfirmMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(context.l10n.no),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text(context.l10n.yesCancel),
              ),
            ],
          ),
        ) ??
        false;
  }

  bool canChangeChef(int? status) {
    return status == null || status == 1;
  }
}
