// lib/utils/cart_globals.dart
import 'package:eat_plus/models/item.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class SelectedProduct {
  final String id;        
  final Item item;
  final String extra;       
  final bool isSelected; 

  SelectedProduct(this.id, this.item, this.extra, this.isSelected);
}

class CartGlobals {
  static final List<SelectedProduct> selectedProductList = [];
  static final ValueNotifier<List<SelectedProduct>> cart =
      ValueNotifier<List<SelectedProduct>>([]);

  // Optional: a simple callback system (like notifyCart)
  static VoidCallback? onCartChanged;
}