class Restaurant {
  final int? restaurantId;
  final String? restaurantName;
  final String? location;
  final String? cuisineType;
  final String? contactInfo;
  final int? restaurantManager;
  final int? availability;
  final int? deleted;
  final String? restaurantPicture;
 

  Restaurant({
    this.restaurantId,
    this.restaurantName,
    this.location,
    this.cuisineType,
    this.contactInfo,
    this.restaurantManager,
    this.availability,
    this.deleted,
    this.restaurantPicture,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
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

    return Restaurant(
      restaurantId: _parseInt(json['RestaurantId']),
      restaurantName: json['RestaurantName']?.toString(),
      location: json['Location']?.toString(),
      cuisineType: json['CuisineType']?.toString(),
      contactInfo: json['ContactInfo']?.toString(),
      restaurantManager: _parseInt(json['RestaurantManager']),
      availability: _parseInt(json['Availability']),
      deleted: _parseInt(json['Deleted']),
      restaurantPicture: json['RestaurantPicture']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'RestaurantId': restaurantId,
        'RestaurantName': restaurantName,
        'Location': location,
        'CuisineType': cuisineType,
        'ContactInfo': contactInfo,
        'RestaurantManager': restaurantManager,
        'Availability': availability,
        'Deleted': deleted,
      };
}
