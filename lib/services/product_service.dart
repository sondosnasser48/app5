import 'package:dio/dio.dart';
import '../config/dio_config.dart';
import '../constants/api_constants.dart';
import '../models/product_api.dart';

// Product service - handles API calls
class ProductService {
  // Create single Dio instance for all requests
  final Dio _dio = DioConfig.getDio();

  // Get all products
  Future<List<ProductApi>> getAllProducts() async {
    try {
      // Send GET request
      final response = await _dio.get(
        ApiConstants.products,
        queryParameters: {'limit': 20}, // Get 20 products
      );

      // If request successful (200)
      if (response.statusCode == 200) {
        // Convert data
        ProductsResponse productsResponse =
        ProductsResponse.fromJson(response.data);
        return productsResponse.products;
      } else {
        throw Exception('Failed to fetch products');
      }
    } on DioException catch (e) {
      // Handle Dio errors
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Connection timeout');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Receive timeout');
      } else if (e.type == DioExceptionType.badResponse) {
        throw Exception('Server error: ${e.response?.statusCode}');
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception('Please check your internet connection');
      } else {
        throw Exception('Error occurred: ${e.message}');
      }
    } catch (e) {
      // Any other error
      throw Exception('Unexpected error: $e');
    }
  }

  // Search for products
  Future<List<ProductApi>> searchProducts(String query) async {
    try {
      final response = await _dio.get(
        ApiConstants.searchProducts,
        queryParameters: {'q': query},
      );

      if (response.statusCode == 200) {
        ProductsResponse productsResponse =
        ProductsResponse.fromJson(response.data);
        return productsResponse.products;
      } else {
        throw Exception('Failed to search products');
      }
    } on DioException catch (e) {
      throw Exception('Search error: ${e.message}');
    }
  }

  // Get single product by ID
  Future<ProductApi> getProductById(int id) async {
    try {
      final response = await _dio.get('${ApiConstants.products}/$id');

      if (response.statusCode == 200) {
        return ProductApi.fromJson(response.data);
      } else {
        throw Exception('Failed to fetch product');
      }
    } on DioException catch (e) {
      throw Exception('Error fetching product: ${e.message}');
    }
  }

  // Get products by category
  Future<List<ProductApi>> getProductsByCategory(String category) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.products}/category/$category',
      );

      if (response.statusCode == 200) {
        ProductsResponse productsResponse =
        ProductsResponse.fromJson(response.data);
        return productsResponse.products;
      } else {
        throw Exception('Failed to fetch category products');
      }
    } on DioException catch (e) {
      throw Exception('Category error: ${e.message}');
    }
  }
}