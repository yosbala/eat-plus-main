import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/models/order_view_model.dart';
import 'package:intl/intl.dart';

class OrderHeader {
  final String? fkInvoiceID;
  final String? chefDetails;
  final String? fkProdId;
  final int? id;
  final double? orderBill;
  final String? orderDate;
  final String? productName;
  final num? qty;
  final double? unitPrice;
  final int? orderStatus;
  final int? orderStatusNew;
  final int? preparationStatus;
  final String? riderDetails;
  final int? salesID;
  final String? invoices;
  final int? otp;
  final List<ItemList>? itemLists;
  final bool? isFeedBackDone;
  final String? receiverDetails;
  final double? totalVAT;
  final double? totalWithoutVAT;
  final double? totalAmount;
  final int? supplierID;
  final int? isPrepared;

  const OrderHeader({
    this.fkInvoiceID,
    this.chefDetails,
    this.fkProdId,
    this.id,
    this.orderBill,
    this.orderDate,
    this.productName,
    this.qty,
    this.unitPrice,
    this.orderStatus,
    this.orderStatusNew,
    this.preparationStatus,
    this.riderDetails,
    this.salesID,
    this.invoices,
    this.otp,
    this.itemLists,
    this.isFeedBackDone,
    this.receiverDetails,
    this.totalVAT,
    this.totalWithoutVAT,
    this.totalAmount,
    this.supplierID,
    this.isPrepared,
  });

  factory OrderHeader.fromJson(Map<String, dynamic> json) {
    return OrderHeader(
      fkInvoiceID: json['FkInvoiceID'] as String?,
      chefDetails: json['ChefDetails'] as String?,
      fkProdId: json['FkProdId'] as String?,
      id: json['Id'] as int?,
      orderBill: json['Order_Bill'] as double?,
      orderDate: json['Order_Date_string'] as String?,
      productName: json['ProductName'] as String?,
      qty: json['Qty'] as num?,
      unitPrice: json['Unit_Price'] as double?,
      orderStatus: json['Orderstatus'] == null
          ? null
          : int.tryParse(json['Orderstatus'].toString()),
      orderStatusNew: json['OrderstatusNew'] as int?,
      preparationStatus: json['PreparationStatus'] as int?,
      riderDetails: json['RiderDetails'] as String?,
      salesID: json['SalesId'] as int?,
      invoices: json['Invoices'] as String?,
      otp: json['Otp'] as int?,
      itemLists: (json['ItemList'] as List<dynamic>?)
          ?.map((e) => ItemList.fromJson(e as Map<String, dynamic>))
          .toList(),
      isFeedBackDone: json['isFeedBackDone'] as bool?,
      receiverDetails: json['ReceiverDetails'] as String?,
      totalVAT: (json['TotalVAT'] as num?)?.toDouble(),
      totalWithoutVAT: (json['TotalWithoutVAT'] as num?)?.toDouble(),
      totalAmount: (json['TotalAmount'] as num?)?.toDouble(),
      supplierID: json['SupplierID'] as int?,
      isPrepared: json['IsPrepared'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'FkInvoiceID': fkInvoiceID,
      'ChefDetails': chefDetails,
      'FkProdId': fkProdId,
      'Id': id,
      'Order_Bill': orderBill,
      'Order_Date': orderDate,
      'ProductName': productName,
      'Qty': qty,
      'UnitPrice': unitPrice,
      'Orderstatus': orderStatus,
      'SalesId': salesID,
      'Invoices': invoices,
      'Otp': otp,
      'ItemList': itemLists?.map((e) => e.toJson()).toList(),
      'isFeedBackDone': isFeedBackDone,
      'ReceiverDetails': receiverDetails,
      'supplierID': supplierID,
      'isPrepared': isPrepared,
    };
  }

  String get displayId => '#${id?.toString().padLeft(3, '0') ?? '000'}';

  String get formattedDate {
    if (orderDate == null) return 'Unknown';
    final format = DateFormat('yyyy-MM-dd h:mm:ss a');

    try {
      final date = format.parse(orderDate!);
      final now = DateTime.now();
      final diff = now.difference(date).inDays;

      if (diff == 0) return 'Today';
      if (diff == 1) return 'Yesterday';
      if (diff < 7) return '$diff days ago';

      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return orderDate!;
    }
  }

  String getFormattedDate(AppLocalizations l10n) {
    if (orderDate == null) return l10n.unknown;
    final format = DateFormat('yyyy-MM-dd h:mm:ss a');

    try {
      final date = format.parse(orderDate!);
      final now = DateTime.now();
      final diff = now.difference(date).inDays;

      if (diff == 0) return l10n.today;
      if (diff == 1) return l10n.yesterday;
      if (diff < 7) return l10n.daysAgo(diff);

      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return orderDate!;
    }
  }

  String getUnifiedStatus(AppLocalizations l10n) {
    final bool isSupplierFlow = (supplierID ?? 0) != 0;

    // Cancelled (highest priority terminal state)
    if (orderStatus == 0) {
      return l10n.statusCancelled;
    }

    // Delivered
    if (orderStatus == 4) {
      return l10n.statusDelivered;
    }

    // Picked
    if (orderStatus == 3) {
      return l10n.statusPicked;
    }

    // Rider assigned
    if (orderStatus == 2) {
      return l10n.statusRiderAssigned;
    }

    // Chef accepted (your custom state)
    // if (orderStatus == 5) {
    //   return l10n.statusChefAccepted;
    // }

    // Chef accepted (ONLY for non-supplier)
    if (!isSupplierFlow && orderStatus == 5) {
      return l10n.statusChefAccepted;
    }

    // Prepared (IMPORTANT: override orderStatus == 1)
    // if (preparationStatus == 2) {
    //   return l10n.statusPrepared;
    // }

    //  PREPARED LOGIC SPLIT
    if (isSupplierFlow) {
      if (isPrepared == 2) {
        return l10n.statusSupplierDispatched;
      }
    } else {
      if (preparationStatus == 2) {
        return l10n.statusPrepared;
      }
    }

    // // Default processing
    // if (orderStatus == 1) {
    //   return l10n.statusInProcess;
    // }

    // Default processing
    if (orderStatus == 1) {
      return isSupplierFlow
          ? l10n.statusSupplierProcessing
          : l10n.statusInProcess;
    }

    // Initial state
    return l10n.statusPlaced;
  }
}

class CompanyDetails {
  final String address;
  final String addressInArabic;
  final String company;
  final String companyLogo;
  final String companyNameArabic;
  final String email;
  final String phone;
  final String returnPolicy;
  final String taxId;
  final String website;

  CompanyDetails({
    required this.address,
    required this.addressInArabic,
    required this.company,
    required this.companyLogo,
    required this.companyNameArabic,
    required this.email,
    required this.phone,
    required this.returnPolicy,
    required this.taxId,
    required this.website,
  });

  factory CompanyDetails.fromJson(Map<String, dynamic> json) {
    return CompanyDetails(
      address: json['address'] as String,
      addressInArabic: json['address_in_arabic'] as String,
      company: json['company'] as String,
      companyLogo: json['company_logo'] as String,
      companyNameArabic: json['company_name_arabic'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      returnPolicy: json['return_policy'] as String,
      taxId: "taxid",
      website: json['website'] as String,
    );
  }
}
