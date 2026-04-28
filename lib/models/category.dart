class Category {
  final String? name; 
  final String? cat_img; 
 final int? supplierId;

  Category({
    this.name,
    this.cat_img,
    this.supplierId, 

  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      name: json['CategoryName'] as String?,
      cat_img: json['CategoryPicture'] as String?,
      supplierId: json['SupplierID'] as int?, // ADD THIS

    );
  }
}