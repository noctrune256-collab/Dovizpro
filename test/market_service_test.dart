import 'package:flutter_test/flutter_test.dart';
import 'package:dovizpro/services/market_service.dart';

void main() {
  group('GoldQuote', () {
    test('converts troy ounce to grams', () {
      final quote = GoldQuote(
        usdPerOunce: 3110.34768,
        updatedAt: DateTime.utc(2026, 12, 20),
      );
      expect(quote.usdPerGram, closeTo(100, 0.0001));
    });
  });

  group('CryptoTicker', () {
    test('parses Binance ticker values', () {
      final ticker = CryptoTicker.fromJson({
        'symbol': 'BTCUSDT',
        'lastPrice': '67250.125',
        'priceChangePercent': '2.45',
        'quoteVolume': '123456789.50',
      });

      expect(ticker.symbol, 'BTCUSDT');
      expect(ticker.price, 67250.125);
      expect(ticker.changePercent, 2.45);
      expect(ticker.quoteVolume, 123456789.50);
    });

    test('accepts numeric values as well as numeric strings', () {
      final ticker = CryptoTicker.fromJson({
        'symbol': 'ETHUSDT',
        'lastPrice': 2500.5,
        'priceChangePercent': -1.25,
        'quoteVolume': 1000,
      });

      expect(ticker.price, 2500.5);
      expect(ticker.changePercent, -1.25);
      expect(ticker.quoteVolume, 1000);
    });

    test('rejects missing or malformed ticker values', () {
      expect(
        () => CryptoTicker.fromJson({
          'symbol': 'BTCUSDT',
          'lastPrice': 'not-a-price',
          'priceChangePercent': '1.0',
          'quoteVolume': '10',
        }),
        throwsFormatException,
      );
    });

    test('rejects non-positive prices and negative volume', () {
      for (final values in [
        {'symbol': 'BTCUSDT', 'lastPrice': '0', 'priceChangePercent': '1', 'quoteVolume': '10'},
        {'symbol': 'BTCUSDT', 'lastPrice': '100', 'priceChangePercent': '1', 'quoteVolume': '-1'},
      ]) {
        expect(() => CryptoTicker.fromJson(values), throwsFormatException);
      }
    });

    test('rejects symbols outside the USDT market format', () {
      expect(
        () => CryptoTicker.fromJson({
          'symbol': 'BTCUSD',
          'lastPrice': '100',
          'priceChangePercent': '1',
          'quoteVolume': '10',
        }),
        throwsFormatException,
      );
    });
  });
}
