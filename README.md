# DövizPro

Android ve iOS için Flutter tabanlı finans takip uygulaması.

## Mevcut özellikler
- Koyu/açık tema tercihini cihazda saklama
- Frankfurter / Avrupa Merkez Bankası günlük referans döviz kurları
- USD, EUR, GBP, TRY ve desteklenen para birimleri arasında çevirici
- USD/TRY için 7, 30, 90 ve 365 günlük geçmiş grafik
- Grafik döneminde değişim yüzdesi, en düşük ve en yüksek değer özeti
- Gold API spot altın ons fiyatı; USD/TRY referansıyla yaklaşık gram/TL gösterimi
- Binance Spot herkese açık API üzerinden seçili 12 kripto paranın fiyatı, 24 saatlik değişimi ve hacmi
- Kripto fiyatlarını dakikada bir yenileme; döviz verilerini beş dakikada bir yenileme
- Cihazda saklanan manuel portföy listesi
- Desteklenen döviz, altın (XAU gram) ve listelenen kripto varlıkları için yaklaşık TL değerlemesi
- Bozuk veya eksik piyasa satırlarını diğer geçerli kripto verilerini kaybetmeden atlama
- Piyasa yanıtlarında sayı, fiyat ve hacim doğrulaması
- Android APK CI derlemesi ve iOS imzasız derleme kontrolü

## Veri kaynakları ve önemli sınırlar
- Döviz kurları Frankfurter API üzerinden ECB günlük referans kurlarıdır; anlık banka alış/satış fiyatı değildir.
- Altın fiyatı Gold API spot USD/ons verisidir; gram/TL değeri ECB USD/TRY referans kuruyla hesaplanır ve kuyumcu alış/satış makasını içermez.
- Kripto fiyatları Binance Spot piyasa verileridir; yalnızca listelenen USDT pariteleri gösterilir.
- BIST verisi henüz uygulamaya entegre edilmemiştir. Borsa İstanbul verileri için sağlayıcı kapsamı ve görüntüleme lisansı uygun bir veri planı gerekir.
- Portföy manuel miktar kaydı tutar ve desteklenen varlıkları yaklaşık piyasa fiyatlarıyla TL cinsinden değerler. Alış maliyeti ve işlem geçmişi tutulmadığından gerçekleşmemiş/gerçekleşmiş kâr-zarar hesabı sunulmaz.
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
