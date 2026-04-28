import 'dart:convert';
import 'package:eat_plus/models/address_data.dart';
import 'package:eat_plus/models/menu_item.dart';
import 'package:eat_plus/models/order_header.dart';
import 'package:eat_plus/models/order_view_model.dart';
import 'package:eat_plus/models/otp_response.dart';
import 'package:eat_plus/models/restaurant.dart';
import 'package:eat_plus/models/verify_response.dart';
import 'package:eat_plus/network/session_manager.dart';
import 'package:eat_plus/screens/map/rider_map_screen.dart';
import 'package:eat_plus/utils/SecurePrefs.dart';
import 'package:eat_plus/utils/cart_globals.dart';
import 'package:eat_plus/utils/util_functions.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../../models/user.dart';
import '../../models/category.dart';
import '../../models/item.dart';

import 'package:flutter/foundation.dart' hide Category;

class ApiService {
  Future<http.Response> _get(Uri url, {bool skipAuthHandling = false}) async {
    _logRequest('GET', url, null);

    final response = await http.get(url, headers: await authHeaders());
    _logResponse(response);

    if (!skipAuthHandling && response.statusCode == 401) {
      await SessionManager.forceLogout();
      throw Exception('Unauthorized');
    }

    return response;
  }

  Future<http.Response> _post(
    Uri url, {
    Object? body,
    bool skipAuthHandling = false,
  }) async {
    _logRequest('POST', url, body);

    final response = await http.post(
      url,
      headers: await authHeaders(),
      body: body,
    );

    _logResponse(response);

    if (!skipAuthHandling && response.statusCode == 401) {
      await SessionManager.forceLogout();
      throw Exception('Unauthorized');
    }

    return response;
  }

  Future<Map<String, dynamic>?> jwtLogin({
    required String mobile,
    required String password,
  }) async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.jwtLogin}');

    try {
      final response = await _post(
        url,
        body: jsonEncode({'mobile': mobile, 'password': password}),
        skipAuthHandling: true,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['token'] != null) return json;
      }
    } catch (e) {
      debugPrintToConsole('jwtLogin error: $e');
    }

    return null;
  }

  /// Returns the Authorization header map if a token is stored, else empty.
  static Future<Map<String, String>> authHeaders() async {
    final token = await SecurePrefs.getString('jwtToken');
    if (token == null || token.isEmpty) {
      return {'Content-Type': 'application/json'};
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  //BY DEFAULT DON'T SKIP AUTH CHECK
  Future<User> getCustomerByMobileAndSaveToPrefs(
    String mobile, {
    bool skipAuth = false,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.getCustomerByMobile}?mobile=$mobile',
    );
    final response = await _get(uri, skipAuthHandling: skipAuth);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch user: ${response.statusCode}');
    }

    final body = response.body.trim();
    if (body.isEmpty) {
      throw Exception('Empty response');
    }

    final Map<String, dynamic> jsonMap = jsonDecode(body);
    final user = User.fromJson(jsonMap);

    await SecurePrefs.setString('user', jsonEncode(user.toJson()));

    return user;
  }

  Future<User> getCustomerByEmailAndSaveToPrefs(
    String email, {
    bool skipAuth = false,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/GetCustomerByEmail?email=$email',
    );
    final response = await _get(uri, skipAuthHandling: skipAuth);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch user: ${response.statusCode}');
    }

    final body = response.body.trim();
    if (body.isEmpty) {
      throw Exception('Empty response');
    }

    final Map<String, dynamic> jsonMap = jsonDecode(body);
    final user = User.fromJson(jsonMap);

    await SecurePrefs.setString('user', jsonEncode(user.toJson()));

    return user;
  }

  Future<User?> getCustomerByEmail(String email) async {
    User? user;
    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/GetCustomerByEmail?email=$email',
      );
      final response = await _get(uri);

      if (response.statusCode != 200) {
        return null;
      }

      final body = response.body.trim();
      if (body.isEmpty) {
        return null;
      }

      final Map<String, dynamic> jsonMap = jsonDecode(body);
      user = User.fromJson(jsonMap);
    } catch (e) {
      printToConsole("getCustomerByEmail", ' Exception $e');
    }
    return user;
  }

  Future<List<Category>> getCategories() async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.getCategories}',
    );

    final response = await _get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch categories: ${response.statusCode}');
    }

    final String body = response.body;
    if (body.isEmpty) {
      throw Exception('Empty response');
    }

    final List<dynamic> jsonList = jsonDecode(body);

    // return jsonList.map((jsonItem) => Category.fromJson(jsonItem as Map<String, dynamic>)).toList();
    return jsonList
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .where((category) {
          final image = category.cat_img; // adjust if field name differs
          return image != null &&
              image.isNotEmpty &&
              image != ApiConstants.noImageUrl;
        })
        .toList();
  }

  Future<List<Item>> getTopSellingItems() async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.getTopSellingProducts}',
    );

    final response = await _get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch categories: ${response.statusCode}');
    }

    final String body = response.body;
    if (body.isEmpty) {
      throw Exception('Empty response');
    }

    final List<dynamic> jsonList = jsonDecode(body);

    return jsonList
        .map((json) => Item.fromJson(json as Map<String, dynamic>))
        .where((item) {
          final image = item.productPicture;
          final restaurandId = item.restaurantId;
          final price = item.productPrice;
          return image != null &&
              image.isNotEmpty &&
              image != ApiConstants.noImageUrl &&
              (restaurandId != null && restaurandId != 0) &&
              (price != null && price != 0.0);
        })
        .toList();
  }

  Future<List<Item>> getProductByCatID(String? category) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.getProductByCatID}?category=$category',
    );

    final response = await _get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch categories: ${response.statusCode}');
    }

    final String body = response.body;
    if (body.isEmpty) {
      throw Exception('Empty response');
    }

    final List<dynamic> jsonList = jsonDecode(body);

    return jsonList
        .map((jsonItem) => Item.fromJson(jsonItem as Map<String, dynamic>))
        .where((item) {
          final image = item.productPicture;
          return image != null &&
              image.isNotEmpty &&
              image != ApiConstants.noImageUrl;
        })
        .toList();
  }

  Future<bool> postAdress(AddressData? addressData) async {
    if (addressData == null) {
      throw Exception('AddressData cannot be null');
    }

    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.saveAddress}');

    final String jsonBody = jsonEncode(addressData.toJson());

    final response = await _post(uri, body: jsonBody);

    if (response.statusCode == 200) {
      final String body = response.body;
      if (body.isEmpty) {
        return true;
      }

      final bool result = jsonDecode(body) as bool;
      return result;
    } else {
      throw Exception(
        'Failed to post address: ${response.statusCode}. Body: ${response.body}',
      );
    }
  }

  Future<OrderResponse?> postOrder(OrderViewModel orderViewModel) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.postSaveOrder}',
    );
    final String jsonBody = jsonEncode(orderViewModel.toJson());

    final response = await _post(uri, body: jsonBody);

    if (response.statusCode != 200) {
      return null;
    }

    if (response.body.isEmpty) {
      return null;
    }
    final Map<String, dynamic> jsonMap = jsonDecode(response.body);
    final OrderResponse result = OrderResponse.fromJson(jsonMap);

    final String? outputMessage = jsonMap['OutputMessage'] as String?;

    if (outputMessage == null) {
      return null;
    }

    if (outputMessage.startsWith('Order Placed Successfully')) {
      return result;
    }

    return null;
  }

  Future<List<Map<String, dynamic>>> getActiveChefs() async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/GetAllChefDetails');

    final response = await _get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch chefs: ${response.statusCode}');
    }

    final String body = response.body;
    if (body.isEmpty) {
      return [];
    }

    final List<dynamic> data = jsonDecode(body);

    return data
        .where(
          (chef) =>
              chef['Status'] == 1 && chef['Name'].toString().trim().isNotEmpty,
        )
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<bool> changeChef({required int saleId, required int chefId}) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.changeChefByChefId}?saleId=$saleId&chefId=$chefId',
    );

    final response = await _post(uri);

    if (response.statusCode != 200) {
      return false;
    }

    if (response.body.isEmpty) {
      return false;
    }

    return jsonDecode(response.body) as bool;
  }

  Future<User?> getSavedUser() async {
    final jsonStr = await SecurePrefs.getString('user');
    if (jsonStr == null || jsonStr.isEmpty) return null;
    return User.fromJson(jsonDecode(jsonStr));
  }

  Future<List<OrderHeader>> getOrdersByCustomerId(int? personId) async {
    if (personId == null) {
      throw Exception('Customer ID is required');
    }

    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.getOrderByCustomerID}?CustId=$personId',
    );

    try {
      final response = await _get(uri);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((json) => OrderHeader.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
          'Failed to fetch orders: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrintToConsole('API ERROR in getOrdersByCustomerId: $e');
      // debugPrintStack(stackTrace: s, label: 'ApiService');
      throw Exception('Network error: $e');
    }
  }

  Future<CompanyDetails?> getCompanyDetails() async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.getCompanyDetails}',
    );

    final response = await _get(uri);
    try {
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return CompanyDetails.fromJson(data);
      } else {
        throw Exception(
          'Failed to fetch orders: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrintToConsole("$e");
    }
  }

  Future<String> registerUser(User user) async {
    var postJson = jsonEncode({
      "firstName": user.firstName,
      "email": user.email,
      "name": user.name,
      "mobile": user.mobile,
      "password": user.password,
    });
    final response = await _post(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.registerCustomer}'),
      body: postJson,
    );

    try {
      if (response.statusCode == 200) {
        return response.body.trim();
      } else {
        return "Registration failed";
      }
    } catch (e) {
      debugPrintToConsole("$e");
    }

    return "Registration failed";
  }

  Future<bool> submitFeedback({
    required int customerID,
    required int saleID,
    required int rating,
    required String suggestion,
    required List<Map<String, dynamic>> feedbackItems,
  }) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/PostSaveFeedBack');

    try {
      final body = jsonEncode({
        'CustomerID': customerID,
        'SaleID': saleID,
        'Rating': rating,
        'Suggestion': suggestion,
        'FeedBackItemList': feedbackItems,
      });

      final response = await _post(url, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }
      return false;
    } catch (e) {
      debugPrintToConsole('submitFeedback error: $e');
      return false;
    }
  }

  // Future<Map<String, dynamic>> search(String query) => searchItemsAndCategories(query);

  // Future<Map<String, dynamic>> searchItemsAndCategories(String query) async {
  //   if (query.trim().isEmpty) {
  //     return {'items': <Item>[], 'categories': <Category>[]};
  //   }

  //   final uri = Uri.parse(
  //     '${ApiConstants.baseUrl}${ApiConstants.searchCategoryEndpoint}?&category=$query',
  //   );

  //   try {
  //     final response = await _get(uri);

  //     if (response.statusCode == 200) {
  //       // Response is a direct array → [ { ... }, { ... } ]
  //       final List<dynamic> jsonList = json.decode(response.body);

  //       // Convert each element to Map<String, dynamic>
  //       final List<Map<String, dynamic>> rawItems = jsonList
  //           .map((e) => e as Map<String, dynamic>)
  //           .toList();

  //       return {
  //         'items': rawItems, // ← List of raw maps (products)
  //         'categories': <Map<String, dynamic>>[], // ← empty for now
  //       };
  //     } else {
  //       debugPrintToConsole(
  //         'Search failed: ${response.statusCode} ${response.body}',
  //       );
  //       throw Exception('Search failed');
  //     }
  //   } catch (e) {
  //     debugPrintToConsole('Search exception: $e');
  //     rethrow;
  //   }
  // }

  Future<List<Item>> searchByCategory(String query) async {
    if (query.trim().isEmpty) return [];
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.searchCategoryEndpoint}?category=${Uri.encodeComponent(query)}',
    );
    return _fetchItemList(uri);
  }

  Future<List<Item>> searchByProduct(String query) async {
    if (query.trim().isEmpty) return [];
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.searchProductEndpoint}?name=${Uri.encodeComponent(query)}',
    );
    return _fetchItemList(uri);
  }

  Future<List<Item>> _fetchItemList(Uri uri) async {
    try {
      final response = await _get(uri);
      if (response.statusCode == 200) {
        final List<dynamic> json = jsonDecode(response.body);
        return json
            .map((e) => Item.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      debugPrintToConsole(
        'Fetch failed: ${response.statusCode} ${response.body}',
      );
      throw Exception('Fetch failed: ${response.statusCode}');
    } catch (e) {
      debugPrintToConsole('_fetchItemList exception: $e');
      rethrow;
    }
  }

  Future<void> sendFcmTokenToServer({
    required String token,
    required int personId,
  }) async {
    printToConsole(
      "fcmToken",
      jsonEncode({"person_id": personId, "device_id": token}),
    );
    final response = await _post(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.sendFCMTokenToServer}'),
      body: jsonEncode({"person_id": personId, "device_id": token}),
    );

    try {
      if (response.statusCode == 200) {
        printToConsole("fcmToken", json.decode(response.body));
        return;
      } else {
        return;
      }
    } catch (e) {
      // debugPrintToConsole("$e");
    }
  }

  Future<List<Restaurant>> getAllRestaurants() async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/GetAllRestaurants');
    try {
      final resp = await _get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) {
        return <Restaurant>[];
      }

      final decoded = json.decode(resp.body);
      if (decoded is List) {
        return decoded
            .map((e) {
              if (e is Map<String, dynamic>) {
                return Restaurant.fromJson(e);
              } else if (e is Map) {
                return Restaurant.fromJson(Map<String, dynamic>.from(e));
              }
              return null;
            })
            .whereType<Restaurant>()
            .toList();
      }

      return <Restaurant>[];
    } catch (e) {
      // log if needed: print('getAllRestaurants error: $e');
      return <Restaurant>[];
    }
  }

  Future<List<MenuItem>> getRecipesByRestaurantId(int restaurantId) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/GetRecipesByRestaurantID?ResId=$restaurantId',
    );
    try {
      final resp = await _get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) {
        return <MenuItem>[];
      }
      final decoded = json.decode(resp.body);
      if (decoded is List) {
        return decoded
            .map((e) {
              if (e is Map<String, dynamic>) {
                return MenuItem.fromJson(e);
              } else if (e is Map) {
                return MenuItem.fromJson(Map<String, dynamic>.from(e));
              }
              return null;
            })
            .whereType<MenuItem>()
            .where((item) => (item.unitPrice ?? 0.0) > 0)
            .toList();
      }
      return <MenuItem>[];
    } catch (e) {
      return <MenuItem>[];
    }
  }

  Future<RiderLocationData> getRiderLocation(
    String orderId,
    String? riderID,
  ) async {
    try {
      final uri = Uri.parse(
        'http://20.56.17.211/Eatplus_Rider_API/api/GetRiderLocation?riderId=$riderID&saleId=$orderId',
      );

      final response = await _get(uri);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        if (data.isNotEmpty) {
          final location = data[0];

          return RiderLocationData(
            LatLng(
              double.parse(location['Lattitude']),
              double.parse(location['Longitude']),
            ),
            DateTime.parse(location['Timestamp']),
          );
        }
      }

      throw Exception('Failed to fetch rider location');
    } catch (e) {
      debugPrintToConsole('ApiService getRiderLocation error: $e');
      rethrow;
    }
  }

  Future<String?> cancelOrder({
    required int saleId,
    required int createdBy,
    required String reason,
  }) async {
    try {
      //  var jsonEncode1 = jsonEncode({
      //     "saleid": saleId,
      //     "createdby": createdBy,
      //     "reqsource": "APP",
      //     "reason": reason,
      //   });
      final response = await _post(
        Uri.parse('${ApiConstants.baseUrl}/PostCancelOrderBySaleID'),
        body: jsonEncode({
          "saleid": saleId,
          "createdby": createdBy,
          "reqsource": "APP",
          "reason": reason,
        }),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is String && decoded.isNotEmpty) {
          return decoded;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getCurrentOrderByCustomerId(
    int? customerId,
  ) async {
    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/GetCurrentOrderByCustomerId?CustId=$customerId',
      );

      final response = await _get(uri);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await SecurePrefs.getString('jwtToken');
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    CartGlobals.cart.value = [];
    await SecurePrefs.clearAll();
  }

  Future<bool> submitSupportRequest({
    required int personId,
    required String subject,
    required String message,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/PostSaveContactUs');

    try {
      final response = await _post(
        uri,
        body: jsonEncode({
          "person_id": personId,
          "Subject": subject.trim(),
          "Message": message.trim(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        bool isSuccess =
            data['person_id'] == personId &&
            data['Subject']?.trim() == subject.trim() &&
            data['Message']?.trim() == message.trim();

        return isSuccess;
      }

      return false;
    } catch (e) {
      debugPrintToConsole('submitSupportRequest error: $e');
      rethrow;
    }
  }

  Future<OtpResponse?> sendEmailOtp(String email) async {
    OtpResponse? otp_response;
    try {
      final response = await _post(
        Uri.parse(
          '${ApiConstants.baseUrl}/SendEmailOtp/SendEmailOTP?Email=$email',
        ),
      );

      final json = jsonDecode(response.body);

      otp_response = OtpResponse.fromJson(json);
    } catch (e) {
      if (kDebugMode) {
        debugPrintToConsole(e.toString());
      }
    }
    return otp_response;
  }

  Future<VerifyResponse?> verifyEmailOtp(String email, String otp) async {
    try {
      final response = await _post(
        Uri.parse(
          '${ApiConstants.baseUrl}/VerifyEmailOtp/VerifyEmailOTP?Email=$email&EnteredOTP=$otp',
        ),
        skipAuthHandling: true,
      );
      if (response.statusCode != 200) {
        return null;
      }

      final json = jsonDecode(response.body);
      final result = VerifyResponse.fromJson(json);
      if (!result.success) {
        return null;
      }

      return result;
    } catch (e) {
      debugPrintToConsole('Error in verifyEmailOtp: $e');
      return null;
    }
  }

  Future<Uint8List?> getSalesInvoice(int saleId) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}GetSalesInvoicePDF?SaleID=$saleId',
    );

    try {
      final response = await _get(url);

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load invoice');
      }
    } catch (e) {
      debugPrintToConsole('getSalesInvoice error: $e');
      rethrow;
    }
  }

  void _logRequest(String method, Uri url, Object? body) {
    if (kDebugMode) {
      debugPrint('═══════════════════════════════════════');
      debugPrint('📤 API REQUEST');
      debugPrint('Method: $method');
      debugPrint('URL: $url');
      if (body != null) {
        debugPrint('Body: $body');
      }
      debugPrint('═══════════════════════════════════════');
    }
  }

  void _logResponse(http.Response response) {
    if (kDebugMode) {
      debugPrint('═══════════════════════════════════════');
      debugPrint('📥 API RESPONSE');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');
      debugPrint('═══════════════════════════════════════');
    }
  }
}

void printToConsole(String tag, String msg) {
  if (kDebugMode) {
    debugPrint('$tag: $msg');
  }
}
