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

  Future<List<double>> fetchUsdTryHistory({int days = 30}) async {
    final end = DateTime.now();
    final start = end.subtract(Duration(days: days));
    String date(DateTime value) =>
        '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
    final uri = Uri.parse('$_base/${date(start)}..${date(end)}?from=USD&to=TRY');
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Geçmiş kur verisi alınamadı (${response.statusCode}).');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final raw = data['rates'] as Map<String, dynamic>? ?? {};
    final entries = raw.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return entries
        .map((entry) => (entry.value as Map<String, dynamic>)['TRY'] as num)
        .map((value) => value.toDouble())
        .toList();
  }
}
