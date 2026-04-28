import 'package:eat_plus/models/item.dart';

class OrderViewModel {
  final String? customerId;
  final List<ItemList>? itemList;
  final bool isSelf; 
  final String? receiverName;
  final String? receiverNumber;
  final String? comment;
  final int? chefID;
  final int? restaurantId;


  const OrderViewModel({
    this.customerId,
    this.itemList,
    required this.isSelf, 
    this.receiverName,
    this.receiverNumber,
    this.comment,
    this.chefID,
     this.restaurantId, 
  });

  factory OrderViewModel.fromJson(Map<String, dynamic> json) {
    return OrderViewModel(
      customerId: json['CustomerID'] as String?,
      
      itemList: (json['ItemList'] as List<dynamic>?)
          ?.map((itemJson) => ItemList.fromJson(itemJson as Map<String, dynamic>))
          .toList(),
      
      isSelf: json['IsSelf'] as bool? ?? false,
      
      receiverName: json['ReceiverName'] as String?,
      receiverNumber: json['ReceiverNumber'] as String?,
      comment: json['Comment'] as String?,
      chefID: json['ChefID'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'CustomerID': customerId,
      
      'ItemList': itemList?.map((item) => item.toJson()).toList(),
      
      'IsSelf': isSelf,
      'ReceiverName': receiverName,
      'ReceiverNumber': receiverNumber,
      'Comment': comment,
      'ChefID' : chefID,
      'restaurantId': restaurantId,

    };
  }
}

class ItemList {
  final String? iName;
  final double? quantity;
  final double? unitPrice;
  final double? discountPrice;
  final int? itemID;
  final String? productPicture;
  final int? restaurantID;

  

  const ItemList({
    this.iName,
    this.quantity,
    this.unitPrice,
    this.discountPrice,
    this.itemID,
    this.productPicture,
    this.restaurantID,
  });

    num get totalAmount {
    // if (orderBill != null) return orderBill!.toDouble();
    if (discountPrice != null && quantity != null) return discountPrice! * quantity!;
    return 0.0;
  }
  
  static Item itemListToItem(ItemList itemList) {
  return Item(
    id: itemList.itemID,                    
    productName: itemList.iName,            
    productPrice: itemList.unitPrice,   
    discountPrice: itemList.discountPrice,
    productPicture: itemList.productPicture,   
    restaurantId: itemList.restaurantID
    // map other fields your Item model has
  );
}

  factory ItemList.fromJson(Map<String, dynamic> json) => ItemList(
        iName: json['I_Name'] as String?,
        quantity: json['Quantity'] as double?,
        unitPrice: json['Unit_Price'] as double?,
        discountPrice: json['DiscountPrice'] as double?,
        itemID: json['ItemID'] as int?,
        productPicture: json['ItemPicture'] as String?,
        restaurantID : json['RestaurantID'] as int?
      );

  Map<String, dynamic> toJson() => {
        'I_Name': iName,
        'Quantity': quantity,
        'Unit_Price':unitPrice,
        'DiscountPrice': discountPrice,
        'ItemID':itemID,
      };

      
}

class OrderResponse {
  final int? customerID;
  final String? fkInvoiceID;
  final String? fkProdId;
  final int? id;
  final String? invoices;
  final List<ItemList>? itemList;
  final double? orderBill;
  final Object? orderDate; // Keeping as Object as per the Java code
  final Object? orderList; // Keeping as Object as per the Java code
  final int? orderstatus;
  final String? outputMessage;
  final String? prodcts;
  final String? productName;
  final double? qty;
  final int? salesId;
  final double? unitPrice;

  const OrderResponse({
    this.customerID,
    this.fkInvoiceID,
    this.fkProdId,
    this.id,
    this.invoices,
    this.itemList,
    this.orderBill,
    this.orderDate,
    this.orderList,
    this.orderstatus,
    this.outputMessage,
    this.prodcts,
    this.productName,
    this.qty,
    this.salesId,
    this.unitPrice,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic>? itemListJson = json['ItemList'];
    final List<ItemList>? parsedItemList = itemListJson != null
        ? itemListJson.map((i) => ItemList.fromJson(i as Map<String, dynamic>)).toList()
        : null;

    return OrderResponse(
      customerID: json['CustomerID'] as int?,
      fkInvoiceID: json['FkInvoiceID'] as String?,
      fkProdId: json['FkProdId'] as String?,
      id: json['Id'] as int?,
      invoices: json['invoices'] as String?, // @Expose fields usually match key
      itemList: parsedItemList,
      orderBill: json['Order_Bill'] as double?,
      orderDate: json['Order_Date'], // Stays as Object
      orderList: json['OrderList'], // Stays as Object
      orderstatus: (json['Orderstatus'] as num?)?.toInt(), // Handles both int/double from JSON
      outputMessage: json['OutputMessage'] as String?,
      prodcts: json['prodcts'] as String?, // @Expose fields usually match key
      productName: json['ProductName'] as String?,
      qty: json['Qty'] as double?,
      salesId: json['SalesId'] as int?,
      unitPrice: json['Unit_Price'] as double?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'CustomerID': customerID,
      'FkInvoiceID': fkInvoiceID,
      'FkProdId': fkProdId,
      'Id': id,
      'invoices': invoices, // Using field name for @Expose field
      'ItemList': itemList?.map((i) => i.toJson()).toList(),
      'Order_Bill': orderBill,
      'Order_Date': orderDate,
      'OrderList': orderList,
      'Orderstatus': orderstatus,
      'OutputMessage': outputMessage,
      'prodcts': prodcts, // Using field name for @Expose field
      'ProductName': productName,
      'Qty': qty,
      'SalesId': salesId,
      'Unit_Price': unitPrice,
    };
  }
}