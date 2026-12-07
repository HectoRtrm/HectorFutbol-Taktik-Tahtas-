Hector Futbol 1.2.1

Windows masaüstü sürümü. Tarayıcı açmadan kendi penceresinde çalışıyor (WinForms + WebView2).

Kurulum
HectorFutbol_Setup.exe dosyasını indirip çalıştırman yeterli. Masaüstündeki kısayoldan uygulamayı açabilirsin. Python, tarayıcı, CMD ya da .NET Runtime kurmana gerek yok. WebView2 Runtime kurulum sırasında otomatik iner, o yüzden kurulumda internet lazım.

Neler var
- Koyu antrasit, zümrüt ve altın renklerinde göz yormayan arayüz
- Açılışta HECTOR TAKTİK karşılama ekranı
- Sezon seçip o sezondaki tüm ligleri listeleme
- Ülke ve lig adına göre arama/filtreleme
- Ligin takımlarını getirip Takım 1 / Takım 2 olarak ekleme
- Kadro, forma numarası, pozisyon ve oyuncu fotoğrafları (API'de varsa)
- Başarılı API cevapları 20 dakika önbellekte tutulur, günlük kotayı az harcar

Nasıl kullanılır
1. "Tüm ligleri getir" düğmesine bas.
2. Sezonu seç, ülkeye ya da lig adına göre ara.
3. Ligi seçip "Takımları listele"ye bas.
4. Takımı seçip "Takım 1'e ekle" veya "Takım 2'ye ekle"ye bas.

Not: API-Football ücretsiz planının günlük istek limiti var. Tüm ligleri listelemek 1 istek, her lig için takım listesi ve her takımın kadrosu ayrı birer istek harcıyor. Sezonlar ve ligler planına göre değişebilir.

1.2.1 değişikliği
Derleme ve setup yolları düzeltildi. build_windows.bat artık proje klasörünü kendisi buluyor, .NET 8 SDK yoksa hata veriyor ve bilgisayarda Inno Setup varsa Setup.exe'yi kendisi üretiyor.
