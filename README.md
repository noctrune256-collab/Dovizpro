# DövizPro

Android ve iOS için Flutter tabanlı finans takip uygulaması.

## Başlangıç sürümü
- Koyu/açık tema
- Döviz referans kurları ve çevirici
- Piyasa listesi ve favoriler
- Yerel portföy kayıtları
- Otomatik veri yenileme
- GitHub Actions ile Android APK derlemesi ve iOS imzasız derleme kontrolü

## Veri kaynağı ve sınırlar
Kur verileri Frankfurter API üzerinden Avrupa Merkez Bankası referans kurları olarak alınır. Bunlar anlık banka alış/satış fiyatları değildir. Altın, BIST ve kripto canlı fiyatları henüz entegre edilmemiştir. Canlı kullanım için lisanslı piyasa veri sağlayıcısı ve API erişimi gerekir.

Portföy bu sürümde manuel kayıt tutar; otomatik değerleme ve yatırım tavsiyesi sunulmaz.

## Geliştirme
Flutter stable ve Dart 3.3+ gerekir.

- `flutter pub get`
- `flutter analyze`
- `flutter test`
- `flutter run`
- Android: `flutter build apk --release`
- iOS (macOS/Xcode): `flutter build ios --release --no-codesign`

Dağıtılabilir iOS IPA için Apple Developer hesabı ve imzalama sertifikaları gerekir.
