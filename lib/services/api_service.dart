import 'dart:convert';
import 'package:http/http.dart' as http;
import '../helpers/config.dart';

class ApiService {

  static Future<Map<String, dynamic>> registerUser(String name, String email, String password) async {
    final response = await http.post(Uri.parse("${Config.baseUrl}auth.php"), body: {
      "action": "register",
      "name": name,
      "email": email,
      "password": password,
    });
    return jsonDecode(response.body);
  }
}