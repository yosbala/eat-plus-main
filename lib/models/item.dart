class Item {
  // Dart properties, using '?' for null safety to allow null values,
  // similar to how Java objects can be null.
  final String? categoryName;
  final String? productName;
  final String? productPicture;
  final double? productPrice;
  final double? discountPrice;
  final int? discountType;
  final double? discount;
  final double? productRating;
  final int? salesid;
  final double? totalQty;
  final int? id;
  final int? restaurantId;
  final String? restaurantName;
 final int? supplierId;


  Item({
    this.categoryName,
    this.productName,
    this.productPicture,
    this.productPrice,
    this.discountPrice,
    this.discountType,
    this.discount,
    this.productRating,
    this.salesid,
    this.totalQty,
    this.id,
    this.restaurantId,
    this.restaurantName,
        this.supplierId, 

  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      categoryName: json['CategoryName'] as String?,
      productName: json['ProductName'] as String?,
      productPicture: json['ProductPicture'] as String?,
      productPrice: json['ProductPrice'] as double?,
      discountPrice: json['DiscountPrice'] as double?,
      discountType: json['DiscountType'] as int?,
      discount: json['Discount'] as double?,
      productRating: json['ProductRating'] is num ? (json['ProductRating'] as num).toDouble() : null,     
      salesid: json['Salesid'] as int?,
      // totalQty: json['TotalQty'] as double?,
      totalQty: json['TotalQty'] is num 
            ? (json['TotalQty'] as num).toDouble() 
            : (json['TotalQty'] is String ? double.tryParse(json['TotalQty']) : null),
      id: json['id'] as int?,
      restaurantId: json['RestaurantID'] as int?,
      restaurantName: json['RestaurantName'] as String?,
    supplierId: json['SupplierID'] as int?, 

    );
  }

  /// Method to convert the [Item] object to a JSON map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'CategoryName': categoryName,
      'ProductName': productName,
      'ProductPicture': productPicture,
      'ProductPrice': productPrice,
      'DiscountPrice': discountPrice,
      'DiscountType': discountType,
      'Discount': discount,
      'ProductRating': productRating,
      'Salesid': salesid,
      'TotalQty': totalQty,
      'id': id,
      'RestaurantID': restaurantId,
      'RestaurantName': restaurantName,
      'SupplierID' : supplierId,
    };
  }
}