class User {
  final int? userid;
  final String? name;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobile;
  final String? password;
  final int? personId;
  final String? zip;
  final String? address;
  final String? lattitude;
  final String? longitude;
  final String? message;
  final int? gender;
  final String? createDt;
  final double? discount;
  final bool? takeaway;

  User({
    this.userid,
    this.name,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
    this.password,
    this.personId,
    this.zip,
    this.address,
    this.lattitude,
    this.longitude,
    this.message,
    this.gender,
    this.createDt,
    this.discount,
    this.takeaway,
  });


  factory User.fromJson(Map<String, dynamic> json) => User(
        userid: json['userid'] is int ? json['userid'] as int : int.tryParse('${json['userid']}'),
        name: json['Name'] as String?,
        firstName: json['FirstName'] as String?,
        lastName: json['LastName'] as String?,
        email: json['Email'] as String?,
        mobile: json['Mobile'] as String?,
        password: json['Password'] as String?,
        personId: json['person_id'] is int ? json['person_id'] as int : int.tryParse('${json['person_id']}'),
        zip: json['zip'] as String?,
        address: json['Address'] as String?,
        lattitude: json['Lattitude'] as String?,
        longitude: json['Longitude'] as String?,
        message: json['Message'] as String?,
        gender: json['Gender'] is int ? json['Gender'] as int : int.tryParse('${json['Gender']}'),
        createDt: json['Create_DT'] as String?,
        discount: (json['Discount'] is num) ? (json['Discount'] as num).toDouble() : double.tryParse('${json['Discount']}'),
        takeaway: json['Takeaway'] is bool ? json['Takeaway'] as bool : (json['Takeaway'] == 'true'),
      );

  Map<String, dynamic> toJson() => {
        'userid': userid,
        'Name': name,
        'FirstName': firstName,
        'LastName': lastName,
        'Email': email,
        'Mobile': mobile,
        'Password': password,
        'person_id': personId,
        'zip': zip,
        'Address': address,
        'Lattitude': lattitude,
        'Longitude': longitude,
        'Message': message,
        'Gender': gender,
        'Create_DT': createDt,
        'Discount': discount,
        'Takeaway': takeaway,
      };

      

    
}
