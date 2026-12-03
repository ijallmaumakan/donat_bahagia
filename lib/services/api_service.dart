import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  // Session State
  static String? token;
  static int currentRoleId = 2; // 1 = Admin, 2 = Pelanggan
  static String currentUserName = '';
  static String currentUserEmail = '';
  static int currentUserId = 0;

  static bool get isAdmin => currentRoleId == 1;

  // Otomatis menyesuaikan host:
  // - Web / Desktop: http://localhost:3000
  // - Android Emulator: http://10.0.2.2:3000
  static String get baseHost {
    if (kIsWeb) {
      return 'http://localhost:3000';
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    } else {
      return 'http://localhost:3000';
    }
  }

  static String get baseUrl => '$baseHost/api';

  static Future<Map<String, dynamic>> login({
    String? email,
    String? password,
    String? name,
    String? year,
    String? month,
  }) async {
    try {
      final Map<String, dynamic> body = {};
      if (email != null && email.isNotEmpty) body['email'] = email;
      if (password != null && password.isNotEmpty) body['password'] = password;
      if (name != null && name.isNotEmpty) body['name'] = name;
      if (year != null && year.isNotEmpty) body['birth_year'] = year;
      if (month != null && month.isNotEmpty) body['birth_month'] = month;

      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final result = data is Map<String, dynamic> ? data : {'token': 'logged_in', 'data': data};
        token = result['token']?.toString();
        currentRoleId = result['role_id'] is int
            ? result['role_id']
            : int.tryParse(result['role_id']?.toString() ?? '2') ?? 2;
        currentUserName = result['name']?.toString() ?? '';
        currentUserEmail = result['email']?.toString() ?? (email ?? '');
        currentUserId = result['id'] is int
            ? result['id']
            : int.tryParse(result['id']?.toString() ?? '0') ?? 0;
        return result;
      } else {
        return {'message': data['message'] ?? 'Login gagal (${response.statusCode})'};
      }
    } catch (e) {
      return {'message': 'Gagal terhubung ke server: $e'};
    }
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    String? email,
    required String password,
    int roleId = 2,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'name': name,
        'password': password,
        'role_id': roleId,
      };
      if (email != null && email.isNotEmpty) body['email'] = email;

      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final result = data is Map<String, dynamic> ? data : {'token': 'registered', 'data': data};
        token = result['token']?.toString();
        currentRoleId = result['role_id'] is int
            ? result['role_id']
            : int.tryParse(result['role_id']?.toString() ?? '2') ?? 2;
        currentUserName = result['name']?.toString() ?? name;
        currentUserEmail = result['email']?.toString() ?? (email ?? '');
        currentUserId = result['id'] is int ? result['id'] : int.tryParse(result['id']?.toString() ?? '0') ?? 0;
        return result;
      } else {
        return {'message': data['message'] ?? 'Registrasi gagal (${response.statusCode})'};
      }
    } catch (e) {
      return {'message': 'Gagal terhubung ke server: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    String? password,
  }) async {
    try {
      final body = {
        'id': currentUserId,
        'name': name,
        'email': email,
      };
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      }
      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        currentUserName = name;
        currentUserEmail = email;
        return {'success': true, 'message': data['message'] ?? 'Profil berhasil diperbarui'};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal update profil'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal koneksi: $e'};
    }
  }

  static void logout() {
    token = null;
    currentRoleId = 2;
    currentUserName = '';
    currentUserEmail = '';
    currentUserId = 0;
  }

  static Future<List<ProductModel>> getProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((item) => ProductModel.fromJson(item)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<List<dynamic>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (_) {}
    return [];
  }

  // Admin: Tambah Donat Baru (Mendukung upload foto ke Cloudinary)
  static Future<Map<String, dynamic>> createProduct({
    required int categoryId,
    required String name,
    required String description,
    required int price,
    required int stock,
    Uint8List? imageBytes,
    String? imageName,
    String? imageUrl,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/products');
      final request = http.MultipartRequest('POST', uri);
      if (token != null) request.headers['Authorization'] = 'Bearer $token';

      request.fields['category_id'] = categoryId.toString();
      request.fields['name'] = name;
      request.fields['description'] = description;
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();

      if (imageBytes != null && imageName != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageName,
        ));
      } else if (imageUrl != null && imageUrl.trim().isNotEmpty) {
        request.fields['image_url'] = imageUrl.trim();
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      return {
        'success': response.statusCode >= 200 && response.statusCode < 300,
        'message': data['message'] ?? 'Berhasil menambah produk',
        'imageUrl': data['image_url'],
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal: $e'};
    }
  }

  // Admin: Edit Donat (Mendukung update foto ke Cloudinary)
  static Future<Map<String, dynamic>> updateProduct({
    required int id,
    required int categoryId,
    required String name,
    required String description,
    required int price,
    required int stock,
    Uint8List? imageBytes,
    String? imageName,
    String? imageUrl,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/products/$id');
      final request = http.MultipartRequest('PUT', uri);
      if (token != null) request.headers['Authorization'] = 'Bearer $token';

      request.fields['category_id'] = categoryId.toString();
      request.fields['name'] = name;
      request.fields['description'] = description;
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();

      if (imageBytes != null && imageName != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageName,
        ));
      } else if (imageUrl != null && imageUrl.trim().isNotEmpty) {
        request.fields['image_url'] = imageUrl.trim();
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      return {
        'success': response.statusCode >= 200 && response.statusCode < 300,
        'message': data['message'] ?? 'Berhasil memperbarui produk',
        'imageUrl': data['image_url'],
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal: $e'};
    }
  }

  // Admin: Hapus Donat
  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/products/$id'),
        headers: {
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );
      final data = jsonDecode(response.body);
      return {
        'success': response.statusCode >= 200 && response.statusCode < 300,
        'message': data['message'] ?? 'Berhasil menghapus produk'
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal: $e'};
    }
  }

  static String getImageUrl(String? imageName) {
    if (imageName == null || imageName.trim().isEmpty) return '';
    final trimmed = imageName.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      if (kIsWeb && !trimmed.contains('/image-proxy')) {
        return '$baseUrl/image-proxy?url=${Uri.encodeComponent(trimmed)}';
      }
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return '$baseHost$trimmed';
    }
    return '$baseHost/$trimmed';
  }
}
