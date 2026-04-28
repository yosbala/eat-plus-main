import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/models/address_data.dart';
import 'package:eat_plus/models/order_view_model.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/screens/map/location_picker_screen.dart';
import 'package:eat_plus/utils/cart_globals.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CheckoutPage extends StatefulWidget {
  final User? user;
  final double totalAmount;
  final List<SelectedProduct> selectedProductList;

  const CheckoutPage({
    super.key,
    this.user,
    required this.totalAmount,
    required this.selectedProductList,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String? selectedPaymentMethod;
  final TextEditingController _instructionsController = TextEditingController();
  bool orderForSomeoneElse = false;
  final TextEditingController _receiverNameController = TextEditingController();
  final TextEditingController _receiverPhoneController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  int? selectedChefId; // To store chosen ChefID
  String? selectedChefName; // Optional: for display
  List<Map<String, dynamic>> chefs = []; // To hold active chefs
  bool isLoadingChefs = false;
  late User? _user;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    _receiverNameController.dispose();
    _receiverPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var l10n = AppLocalizations.of(context)!;
    int? restaurantID = widget.selectedProductList.first.item?.restaurantId;

    // final user = widget.user;
    final user = _user;
    final address = user?.address;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l10n.deliveryDetails),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Info
              Text(
                "${user?.firstName} ${user?.lastName}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                (user?.mobile?.isNotEmpty == true)
                    ? user!.mobile!
                    : user?.email ?? l10n.noContactInfo,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // Saved Address
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     const Text(
              //       'Saved Address',
              //       style: TextStyle(fontWeight: FontWeight.w600),
              //     ),
              //     // ElevatedButton(
              //     //   onPressed: () {
              //     //
              //     //   },
              //     //   style: ElevatedButton.styleFrom(
              //     //     backgroundColor: Colors.orange,
              //     //     foregroundColor: Colors.white,
              //     //     padding: const EdgeInsets.symmetric(horizontal: 16),
              //     //     shape: RoundedRectangleBorder(
              //     //       borderRadius: BorderRadius.circular(8),
              //     //     ),
              //     //   ),
              //     //   child: const Text('Add New'),
              //     // ),
              //   ],
              // ),
              GestureDetector(
                onTap: _pickLocation,
                // OR always allow change:
                // onTap: _pickLocation,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: (address == null || address.isEmpty)
                        ? Colors.orange.shade50
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          (address == null || address.isEmpty)
                              ? l10n.tapToSelectLocation
                              : address,
                          style: TextStyle(
                            fontSize: 14,
                            color: (address == null || address.isEmpty)
                                ? Colors.orange.shade700
                                : Colors.black,
                          ),
                        ),
                      ),
                      if (address != null && address.isNotEmpty)
                        const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              // const SizedBox(height: 8),
              // Container(
              //   width: double.infinity,
              //   padding: const EdgeInsets.all(12),
              //   decoration: BoxDecoration(
              //     border: Border.all(color: Colors.grey.shade300),
              //     borderRadius: BorderRadius.circular(8),
              //   ),
              //   child: Text(
              //     address ?? 'No address saved',
              //     style: const TextStyle(fontSize: 14),
              //   ),
              // ),
              const SizedBox(height: 20),

              // Order for someone else
              Row(
                children: [
                  Checkbox(
                    value: orderForSomeoneElse,
                    onChanged: (val) {
                      setState(() => orderForSomeoneElse = val ?? false);
                    },
                  ),
                  Text(l10n.orderForSomeoneElse),
                ],
              ),
              if (orderForSomeoneElse) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _receiverNameController,
                  validator: (v) =>
                      v!.trim().isEmpty ? l10n.nameRequired : null,
                  decoration: InputDecoration(
                    labelText: l10n.recipientNameLabel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _receiverPhoneController,
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      v!.trim().isEmpty ? l10n.phoneRequired : null,
                  decoration: InputDecoration(
                    labelText: l10n.recipientPhoneLabel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // Cooking Instructions
              Text(
                l10n.instructions,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _instructionsController,
                decoration: InputDecoration(
                  hintText: l10n.instructionsHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 20),

              //Select chef
              // if (restaurantID == 4) ...[
              //   Text(
              //     l10n.chooseChef,
              //     style: TextStyle(fontWeight: FontWeight.w600),
              //   ),
              //   const SizedBox(height: 8),
              //   GestureDetector(
              //     onTap: () => _showChefSelectionDialog(),
              //     child: Container(
              //       width: double.infinity,
              //       padding: const EdgeInsets.symmetric(
              //         vertical: 16,
              //         horizontal: 12,
              //       ),
              //       decoration: BoxDecoration(
              //         border: Border.all(color: Colors.grey.shade300),
              //         borderRadius: BorderRadius.circular(8),
              //         color: selectedChefId == null
              //             ? Colors.white
              //             : Colors.orange.shade50,
              //       ),
              //       child: Row(
              //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //         children: [
              //           Text(
              //             selectedChefId == null
              //                 ? l10n.tapToSelectChef
              //                 : l10n.selectedChef(selectedChefName ?? ""),
              //             style: TextStyle(
              //               color: selectedChefId == null
              //                   ? Colors.grey
              //                   : Colors.orange.shade700,
              //               fontWeight: selectedChefId == null
              //                   ? FontWeight.normal
              //                   : FontWeight.w600,
              //             ),
              //           ),
              //           Icon(
              //             Icons.arrow_forward_ios,
              //             size: 16,
              //             color: Colors.grey.shade600,
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ],

              // Payment Type
              Text(
                l10n.paymentType,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),
              // RadioListTile<String>(
              //   title:  Text(l10n.onlinePayment),
              //   subtitle:  Text(l10n.onlinePaymentSub),
              //   value: 'online',
              //   groupValue: selectedPaymentMethod,
              //   onChanged: (val) => setState(() => selectedPaymentMethod = val),
              // ),
              RadioListTile<String>(
                title: Text(l10n.cashOnDelivery),
                value: 'cod',
                groupValue: selectedPaymentMethod,
                onChanged: (val) => setState(() => selectedPaymentMethod = val),
              ),
              const SizedBox(height: 30),

              // Total Amount
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.totalAmount,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'SAR. ${widget.totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Proceed to Checkout
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: selectedPaymentMethod == null
                      ? null
                      : () async {
                          final address = _user?.address;
                          if (address == null || address.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.l10n.tapToSelectLocation),
                              ),
                            );
                            return;
                          }

                          _showLoadingDialog(context);
                          if (!_formKey.currentState!.validate() &&
                              orderForSomeoneElse) {
                            _dismissLoadingDialog(context);
                            return;
                          }

                          final Map<String, List<SelectedProduct>>
                          groupedProducts = {};

                          for (var product in widget.selectedProductList) {
                            final String? itemId = product.item?.id?.toString();
                            if (itemId != null) {
                              groupedProducts
                                  .putIfAbsent(itemId, () => [])
                                  .add(product);
                            }
                          }

                          final List<ItemList>
                          itemLists = groupedProducts.entries.map((entry) {
                            final String itemId = entry.key;
                            final List<SelectedProduct> products = entry.value;

                            final double quantity = products.length.toDouble();

                            final productItem = products.first.item;

                            return ItemList(
                              iName: productItem?.productName,
                              itemID: int.parse(itemId),
                              quantity: quantity,
                              unitPrice: productItem?.productPrice,
                            );
                          }).toList();

                          final bool isSelfOrder = !orderForSomeoneElse;
                          final String? commentText =
                              _instructionsController.text.trim().isEmpty
                              ? ""
                              : _instructionsController.text.trim();
                          final String? customerId = widget.user?.personId
                              ?.toString();

                          final String receiverName = orderForSomeoneElse
                              ? _receiverNameController.text.trim()
                              : "${widget.user?.firstName} ${widget.user?.lastName}";

                          final String receiverNumber = orderForSomeoneElse
                              ? _receiverPhoneController.text.trim()
                              : widget.user?.mobile ?? '';

                          final int? restaurantId = widget
                              .selectedProductList
                              .first
                              .item
                              ?.restaurantId;

                          final orderViewModel = OrderViewModel(
                            customerId: customerId,
                            isSelf: isSelfOrder,
                            itemList: itemLists,
                            comment: commentText,
                            receiverName: receiverName,
                            receiverNumber: receiverNumber,
                            chefID: selectedChefId,
                            restaurantId: restaurantId,
                          );

                          try {
                            ApiService apiService = ApiService();
                            final OrderResponse? orderResponse =
                                await apiService.postOrder(orderViewModel);
                            _dismissLoadingDialog(context);

                            if (orderResponse != null) {
                              CartGlobals.cart.value = [];
                              _showResultDialog(
                                context,
                                title: l10n.orderSuccessTitle,
                                message: l10n.orderSuccessMsg,
                                isSuccess: true,
                              );
                            } else {
                              _showResultDialog(
                                context,
                                title: l10n.orderFailedTitle,
                                message:
                                    orderResponse?.outputMessage ??
                                    l10n.connectionErrorMsg,
                                isSuccess: false,
                              );
                            }
                          } catch (e) {
                            _dismissLoadingDialog(context);
                            _showResultDialog(
                              context,
                              title: l10n.orderFailedTitle,
                              message: l10n.connectionErrorMsg,
                              isSuccess: false,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    l10n.proceedToCheckout,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickLocation() async {
    final pickedData = await Navigator.push<PickedData>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LocationPickerScreen(user: _user, apiService: ApiService()),
      ),
    );

    if (pickedData != null && widget.user != null) {
      AddressData addressData = AddressData(
        person_id: widget.user!.personId,
        address: pickedData.address,
        lattitude: pickedData.latLong.latitude.toString(),
        longitude: pickedData.latLong.longitude.toString(),
      );

      try {
        final apiService = ApiService();

        final bool success = await apiService.postAdress(addressData);

        if (!success) return;

        final user = widget.user;
        if (user == null) return;

        final mobile = user.mobile;
        final email = user.email;

        User updatedUser;

        if (mobile == null || mobile.isEmpty) {
          if (email == null || email.isEmpty) return;

          updatedUser = await apiService.getCustomerByEmailAndSaveToPrefs(
            email,
          );
        } else {
          updatedUser = await apiService.getCustomerByMobileAndSaveToPrefs(
            mobile,
          );
        }

        if (!mounted) return;

        //NO NEED TO SAVE TO LOCAL BECAUSE WE ARE ALREADY SAVING TO LOCAL IN THE API CALL!!

        // Trigger parent rebuild if needed – since CheckoutPage is pushed,
        // we just show success and the address will update on next visit
        setState(() {
          _user = updatedUser;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.locationUpdated(pickedData.address)),
            duration: const Duration(seconds: 2),
          ),
        );
        // Force rebuild to show new address immediately
        setState(() {});
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.operationFailed),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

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
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.noChefs)));
      } finally {
        setState(() => isLoadingChefs = false);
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
                          // 2. Rating Display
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
                      },
                    );
                  },
                ),
        ),
        actions: [
          if (selectedChefId != null)
            TextButton(
              onPressed: () {
                setState(() {
                  selectedChefId = null;
                  selectedChefName = null;
                });
                Navigator.pop(ctx);
              },
              child: Text(context.l10n.clearSelection),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
  }

  void _showResultDialog(
    BuildContext context, {
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final platform = Theme.of(context).platform;

        final onOkPressed = () {
          Navigator.of(context).pop(); // Close the dialog
          if (isSuccess) {
            Navigator.of(context).pop(true);
          }
        };

        if (platform == TargetPlatform.iOS) {
          return CupertinoAlertDialog(
            title: Text(title, style: TextStyle()),
            content: Text(message),
            actions: <Widget>[
              CupertinoDialogAction(
                child: Text(context.l10n.ok),
                onPressed: onOkPressed,
              ),
            ],
          );
        } else {
          return AlertDialog(
            title: Text(title, style: TextStyle()),
            content: Text(message),
            actions: <Widget>[
              TextButton(child: Text(context.l10n.ok), onPressed: onOkPressed),
            ],
          );
        }
      },
    );
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  void _dismissLoadingDialog(BuildContext context) {
    Navigator.of(context).pop();
  }
}
