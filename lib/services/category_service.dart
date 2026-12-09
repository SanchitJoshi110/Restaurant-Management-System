import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class CategoryService {
  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>> getCategories() async {
    try {
      final response = await _dio.post(
        "get_categories.php",
        data: {
          "restaurantId": UserSession.restaurantId,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> addCategory(String name) async {
    try {
      final response = await _dio.post(
        "add_category.php",
        data: {
          "name": name,
          "restaurantId": UserSession.restaurantId,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateCategory({
    required int id,
    required String name,
  }) async {
    try {
      final response = await _dio.post(
        "update_category.php",
        data: {
          "id": id,
          "name": name,
          "restaurantId": UserSession.restaurantId,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }

  /// [categories] is a list of `{"categId": ..., "displayOrder": ...}`
  /// pairs, saved in a single request/transaction on the server.
  Future<Map<String, dynamic>> updateCategoryOrderBulk(
      List<Map<String, dynamic>> categories,
      ) async {
    try {
      final response = await _dio.post(
        "update_category_order.php",
        data: {
          "categories": categories,
          "restaurantId": UserSession.restaurantId,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }
}
