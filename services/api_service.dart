import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'http://10.0.2.2:3000'; 

  // -------------------- User --------------------
  static Future<http.Response> signup(
    String email,
    String password,
    String phone,
  ) {
    return http.post(
      Uri.parse('$baseUrl/signup'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
        'phone_number': phone,
      }),
    );
  }

  static Future<http.Response> login(String email, String password) {
    return http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );
  }

  // -------------------- Contacts --------------------
  static Future<http.Response> getContacts(int userId) {
    return http.get(Uri.parse('$baseUrl/contacts/$userId'));
  }

  static Future<http.Response> getContactById(int contactId) {
    return http.get(Uri.parse('$baseUrl/contacts/detail/$contactId'));
  }

  static Future<http.Response> addContact(Map<String, dynamic> contact) {
    return http.post(
      Uri.parse('$baseUrl/contacts'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(contact),
    );
  }

  static Future<http.Response> editContact(
    int contactId,
    Map<String, dynamic> contact,
  ) {
    return http.put(
      Uri.parse('$baseUrl/contacts/$contactId'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(contact),
    );
  }

  static Future<http.Response> deleteContact(int contactId) {
    return http.delete(
      Uri.parse('$baseUrl/contacts/$contactId'),
      headers: {'Content-Type': 'application/json'},
    );
  }

  // -------------------- Favorites --------------------
  static Future<http.Response> addFavorite(int userId, int contactId) {
    return http.post(
      Uri.parse('$baseUrl/favorites'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'user_id': userId, 'contact_id': contactId}),
    );
  }

  static Future<http.Response> removeFavorite(int userId, int contactId) {
    return http.delete(
      Uri.parse('$baseUrl/favorites'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'user_id': userId, 'contact_id': contactId}),
    );
  }

  static Future<http.Response> getFavorites(int userId) {
    return http.get(Uri.parse('$baseUrl/favorites/$userId'));
  }
}
