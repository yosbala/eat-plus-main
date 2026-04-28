class AddressData {
  final int? person_id; 
  final String? address; 
  final String? lattitude;
  final String? longitude;

    AddressData({
    this.person_id,
    this.address,
    this.lattitude,
    this.longitude,
  });

   factory AddressData.fromJson(Map<String, dynamic> json) {
    return AddressData(
      person_id: json['person_id'] as int?,
      address: json['Address'] as String?,
      lattitude: json['Lattitude'] as String?,
      longitude: json['Longitude'] as String?,

    );
  }
  Map<String, dynamic> toJson() {
    return {
      'person_id': person_id,
      'Address': address, // Ensure the keys match what your API expects
      'Lattitude': lattitude,
      'Longitude': longitude,
    };
  }
}