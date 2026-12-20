# DövizPro

Android ve iOS için Flutter tabanlı finans takip uygulaması.

## Mevcut özellikler
- Koyu/açık tema tercihini cihazda saklama
- Frankfurter / Avrupa Merkez Bankası günlük referans döviz kurları
- USD, EUR, GBP, TRY ve desteklenen para birimleri arasında çevirici
- USD/TRY için 7, 30, 90 ve 365 günlük geçmiş grafik
- Grafik döneminde değişim yüzdesi, en düşük ve en yüksek değer özeti
- Binance Spot herkese açık API üzerinden seçili 12 kripto paranın fiyatı, 24 saatlik değişimi ve hacmi
- Kripto fiyatlarını dakikada bir yenileme; döviz verilerini beş dakikada bir yenileme
- Cihazda saklanan manuel portföy listesi
- Android APK CI derlemesi ve iOS imzasız derleme kontrolü

## Veri kaynakları ve önemli sınırlar
- Döviz kurları Frankfurter API üzerinden ECB günlük referans kurlarıdır; anlık banka alış/satış fiyatı değildir.
- Kripto fiyatları Binance Spot piyasa verileridir; yalnızca listelenen USDT pariteleri gösterilir.
- Altın ve BIST fiyatları henüz uygulamaya entegre edilmemiştir. Bunları güvenilir ve kullanım lisansı uygun bir veri sağlayıcısına bağlamak için sağlayıcı/API erişimi gerekir.
- Portföy şimdilik manuel kayıt tutar; varlıkların otomatik piyasa değerlemesi ve kâr/zarar hesabı henüz yoktur.
- Uygulama yatırım tavsiyesi vermez. Piyasa verileri gecikebilir, değişebilir veya servis sağlayıcısına bağlı olarak geçici olarak kullanılamayabilir.

## Derleme
Flutter stable ve Dart 3.3+ gerekir.

- `flutter pub get`
- `flutter analyze`
- `flutter test`
- `flutter run`
- Android: `flutter build apk --release`
- iOS (macOS/Xcode): `flutter build ios --release --no-codesign`

Dağıtılabilir iOS IPA için Apple Developer hesabı ve imzalama sertifikaları gerekir.
