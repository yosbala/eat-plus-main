
import 'package:eat_plus/models/user.dart';

class VerifyResponse {
  final bool success;
  final String message;
  final User? apiUser;
  final String? token;

  VerifyResponse({required this.success, required this.message, this.apiUser,this.token});

  factory VerifyResponse.fromJson(Map<String, dynamic> json) {
    return VerifyResponse(
      success: json['success'] == true,
      message: json['message'] ?? '',
      apiUser:
          json['user'] != null ? User.fromJson(json['user']) : null,
      token: json['token'] ?? '',
    );
  }

}
