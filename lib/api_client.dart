import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  static const _base = 'https://open.er-api.com/v6/latest';

  Future<Map<String, dynamic>> getRates(String baseCurrency) async {
    final url = Uri.parse('$_base/$baseCurrency');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['result'] != 'success') {
      throw Exception('API error: ${data['error-type'] ?? 'unknown'}');
    }
    return data;
  }
}