# Aura Widgets

9 widget turu iceren iOS 17+ SwiftUI uygulama ve WidgetKit projesi:

- Saat ve tarih
- Motivasyon
- Hava durumu
- Pil durumu
- Takvim
- Gunluk gorevler
- Geri sayim
- Favori fotograf
- Hizli kisayol

## macOS'ta derleme

1. macOS'ta Xcode 15 veya daha yeni surumu acin.
2. `AestheticWidgets.xcodeproj` dosyasini acin.
3. Signing & Capabilities bolumunden Apple Developer veya ucretsiz Apple ID ile takim secin.
4. App ve Widget hedeflerinin ikisinde de `AestheticWidgets` Apple Developer App Group'ini dogrulayin.
5. iPhone 15 bagli veya Simulator secili iken Build edin.
6. IPA icin `Product > Archive`, ardindan `Distribute App > Development` veya `Ad Hoc` secin.

Sideloadly veya AltStore ile ucretsiz Apple ID kullanacaksaniz, Signing seciminde Development otomatik imza kullanin ve export edilen `.ipa` dosyasini cihazda yukleyin.

Bu ortam Windows oldugu icin Xcode derlemesi ve IPA imzalama burada yapilamaz.
