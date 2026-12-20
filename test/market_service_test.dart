import 'package:flutter_test/flutter_test.dart';
import 'package:dovizpro/services/market_service.dart';

void main() {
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
  });
}
