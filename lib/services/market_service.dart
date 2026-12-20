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
    final rates = raw.map((key, value) => MapEntry(key, (value as num).toDouble()));
    rates[base] = 1.0;
    return rates;
  }



  Future<GoldQuote> fetchGoldSpot() async {
    final uri = Uri.https('api.gold-api.com', '/price/XAU');
    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Altın fiyat servisi yanıt vermedi (${response.statusCode}).');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final price = (data['price'] as num?)?.toDouble();
    final updated = DateTime.tryParse(data['updatedAt'] as String? ?? '');
    if (price == null || price <= 0 || updated == null) {
      throw Exception('Altın fiyat servisi geçersiz veri döndürdü.');
    }
    return GoldQuote(usdPerOunce: price, updatedAt: updated.toUtc());
  }

  Future<List<CryptoTicker>> fetchCryptoTickers() async {
    const symbols = [
      'BTCUSDT', 'ETHUSDT', 'BNBUSDT', 'SOLUSDT', 'XRPUSDT',
      'DOGEUSDT', 'ADAUSDT', 'TRXUSDT', 'AVAXUSDT', 'LINKUSDT',
      'DOTUSDT', 'LTCUSDT',
    ];
    final uri = Uri.https(
      'data-api.binance.vision',
      '/api/v3/ticker/24hr',
      {'symbols': jsonEncode(symbols)},
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Kripto fiyat servisi yanıt vermedi (${response.statusCode}).');
    }
    final data = jsonDecode(response.body) as List<dynamic>;
    final tickers = data
        .map((item) => CryptoTicker.fromJson(item as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.quoteVolume.compareTo(a.quoteVolume));
    return tickers;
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


class CryptoTicker {
  final String symbol;
  final double price;
  final double changePercent;
  final double quoteVolume;

  const CryptoTicker({
    required this.symbol,
    required this.price,
    required this.changePercent,
    required this.quoteVolume,
  });

  factory CryptoTicker.fromJson(Map<String, dynamic> json) => CryptoTicker(
    symbol: json['symbol'] as String,
    price: double.parse(json['lastPrice'] as String),
    changePercent: double.parse(json['priceChangePercent'] as String),
    quoteVolume: double.parse(json['quoteVolume'] as String),
  );
}


class GoldQuote {
  final double usdPerOunce;
  final DateTime updatedAt;

  const GoldQuote({required this.usdPerOunce, required this.updatedAt});

  double get usdPerGram => usdPerOunce / 31.1034768;
}
