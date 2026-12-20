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
    final rates = <String, double>{};
    for (final entry in raw.entries) {
      final value = entry.value;
      if (value is num && value.isFinite && value > 0) {
        rates[entry.key] = value.toDouble();
      }
    }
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
    final rawPrice = data['price'];
    final price = rawPrice is num ? rawPrice.toDouble() : null;
    final updated = DateTime.tryParse(data['updatedAt'] as String? ?? '');
    if (price == null || !price.isFinite || price <= 0 || updated == null) {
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
    final tickers = <CryptoTicker>[];
    for (final item in data) {
      if (item is! Map<String, dynamic>) continue;
      try {
        tickers.add(CryptoTicker.fromJson(item));
      } on FormatException {
        // Ignore a malformed market row without discarding valid markets.
      }
    }
    if (tickers.isEmpty) {
      throw Exception('Kripto servisi geçerli piyasa verisi döndürmedi.');
    }
    tickers.sort((a, b) => b.quoteVolume.compareTo(a.quoteVolume));
    return tickers;
  }

  Future<List<double>> fetchUsdTryHistory({int days = 30}) async {
    if (days <= 0 || days > 3650) {
      throw ArgumentError.value(days, 'days', '1 ile 3650 arasında olmalı.');
    }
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
    final values = <double>[];
    for (final entry in entries) {
      final row = entry.value;
      if (row is! Map<String, dynamic>) continue;
      final value = row['TRY'];
      if (value is num && value.isFinite && value > 0) {
        values.add(value.toDouble());
      }
    }
    return values;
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

  factory CryptoTicker.fromJson(Map<String, dynamic> json) {
    final symbol = json['symbol'];
    final price = _number(json['lastPrice']);
    final change = _number(json['priceChangePercent']);
    final volume = _number(json['quoteVolume']);
    if (symbol is! String ||
        !RegExp(r'^[A-Z0-9]+USDT$').hasMatch(symbol) ||
        price == null || !price.isFinite || price <= 0 ||
        change == null || !change.isFinite ||
        volume == null || !volume.isFinite || volume < 0) {
      throw const FormatException('Geçersiz kripto ticker verisi.');
    }
    return CryptoTicker(
      symbol: symbol,
      price: price,
      changePercent: change,
      quoteVolume: volume,
    );
  }

  static double? _number(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}

class GoldQuote {
  final double usdPerOunce;
  final DateTime updatedAt;

  const GoldQuote({required this.usdPerOunce, required this.updatedAt});

  double get usdPerGram => usdPerOunce / 31.1034768;
}
