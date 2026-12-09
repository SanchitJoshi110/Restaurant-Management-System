import '../core/network/api_client.dart';

class RestaurantService {
  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>> createRestaurant({
    required String restaurantName,
    required String restaurantCode,
    required String dealerType,
    required String adminUsername,
    required String adminPassword,
    required String onboardingSecret,
    String? reportTemplate,
    String? mobile1,
    String? mobile2,
    String? phone,
    String? email,
    String? website,
    String? address1,
    String? address2,
    String? city,
    required String state,
    String? country,
    String? pincode,
    String? gstNo,
    String? panNo,
    String? fssaiNo,
  }) async {
    final response = await _dio.post(
      "create_restaurant.php",
      data: {
        "restaurantName": restaurantName,
        "restaurantCode": restaurantCode,
        "dealerType": dealerType,
        "adminUsername": adminUsername,
        "adminPassword": adminPassword,
        "onboardingSecret": onboardingSecret,
        "reportTemplate": reportTemplate,
        "mobile1": mobile1,
        "mobile2": mobile2,
        "phone": phone,
        "email": email,
        "website": website,
        "address1": address1,
        "address2": address2,
        "city": city,
        "state": state,
        "country": country,
        "pincode": pincode,
        "gstNo": gstNo,
        "panNo": panNo,
        "fssaiNo": fssaiNo,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Fetches the logged-in Admin's own restaurant profile - used by the
  /// "Manage Restaurant" screen to prefill the (reused) onboarding form for
  /// editing.
  Future<Map<String, dynamic>> getRestaurantDetails() async {
    final response = await _dio.get("get_restaurant_details.php");
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> updateRestaurant({
    required String restaurantName,
    required String dealerType,
    String? reportTemplate,
    String? mobile1,
    String? mobile2,
    String? phone,
    String? email,
    String? website,
    String? address1,
    String? address2,
    String? city,
    required String state,
    String? country,
    String? pincode,
    String? gstNo,
    String? panNo,
    String? fssaiNo,
    String? upiId,
  }) async {
    final response = await _dio.post(
      "update_restaurant.php",
      data: {
        "restaurantName": restaurantName,
        "dealerType": dealerType,
        "reportTemplate": reportTemplate,
        "mobile1": mobile1,
        "mobile2": mobile2,
        "phone": phone,
        "email": email,
        "website": website,
        "address1": address1,
        "address2": address2,
        "city": city,
        "state": state,
        "country": country,
        "pincode": pincode,
        "gstNo": gstNo,
        "panNo": panNo,
        "fssaiNo": fssaiNo,
        "upiId": upiId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<List<Map<String, dynamic>>> getGstStates() async {
    final response = await _dio.get("get_gst_states.php");
    final data = Map<String, dynamic>.from(response.data);

    if (data["status"] != true) return [];

    return List<Map<String, dynamic>>.from(
      (data["data"] as List).map((e) => Map<String, dynamic>.from(e)),
    );
  }
}
