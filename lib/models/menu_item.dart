import 'package:eat_plus/models/item.dart';

class MenuItem {
  final int? restaurantId;
  final String? restaurantName;
  final int? itemId;
  final String? name;
  final double? quantity;
  final double? unitPrice;
  final String? otp;
  final String? itemPicture;
  final int? discountType;
  final double? discount;
  final double? discountPrice;
  final int? discountPercentage;
  final double? saveDiscountPrice;

  MenuItem({
    this.restaurantId,
    this.restaurantName,
    this.itemId,
    this.name,
    this.quantity,
    this.unitPrice,
    this.otp,
    this.itemPicture,
    this.discountType,
    this.discount,
    this.discountPrice,
    this.discountPercentage,
    this.saveDiscountPrice,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    int? _parseInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is double) return v.toInt();
      try {
        return int.parse(v.toString());
      } catch (_) {
        return null;
      }
    }

    double? _parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      try {
        return double.parse(v.toString());
      } catch (_) {
        return null;
      }
    }

    return MenuItem(
      restaurantId: _parseInt(json['RestaurantID'] ?? json['RestaurantId']),
      restaurantName: json['RestaurantName']?.toString(),
      itemId: _parseInt(json['id']),
      name: json['ProductName']?.toString(),
      quantity: _parseDouble(json['RecipeQty']),
      unitPrice: _parseDouble(json['ProductPrice']),
      otp: json['Otp']?.toString(),
      itemPicture: json['ProductPicture']?.toString(),
      discountType: _parseInt(json['DiscountType']),
      discount: _parseDouble(json['Discount']),
      discountPrice: _parseDouble(json['DiscountPrice']),
      saveDiscountPrice: _parseDouble(json['SaveDiscountPrice']),
      discountPercentage: _parseInt(json['PercentageDiscountPrice']),
    );
  }

  Map<String, dynamic> toJson() => {
        'RestaurantID': restaurantId,
        'ItemID': itemId,
        'I_Name': name,
        'Quantity': quantity,
        'Unit_Price': unitPrice,
        'Otp': otp,
        'ItemPicture': itemPicture,
        'DiscountType': discountType,
        'Discount': discount,
        'DiscountPrice': discountPrice,
        'DiscountPercentage': discountPercentage,
        'SaveDiscountPrice': saveDiscountPrice,
      };
}

Item menuItemToItem(MenuItem m) {
  return Item(
    id: m.itemId,
    productName: m.name,
    productPrice: m.unitPrice,
    discountPrice: m.discountPrice,
    discount: m.discount,
    productPicture: m.itemPicture,
    productRating: 0.0, 
    restaurantId: m.restaurantId,
    restaurantName: m.restaurantName,
  );
}
