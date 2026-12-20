import 'dart:convert';
import 'package:http/http.dart' as http;

class MarketService {
  static const _base = 'https://api.frankfurter.app';

  Future<Map<String, double>> fetchRates({String base = 'USD'}) async {
    final uri = Uri.parse('$_base/latest?from=$base');
    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Kur servisi yanıt vermedi (${response.statusCode}).');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final raw = data['rates'] as Map<String, dynamic>? ?? {};
    return raw.map((key, value) => MapEntry(key, (value as num).toDouble()));
  }
}
