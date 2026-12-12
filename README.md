# Hector Futbol – Taktik Tahtası

Maç öncesi taktik anlatmak için yaptığım basit bir Windows uygulaması.

Takımı ve dizilişi seçiyorsun (4-4-2, 4-3-3, 4-2-3-1 gibi), oyuncuları sahada istediğin yere sürüklüyorsun. Ok, koşu çizgisi, taralı bölge ve yazıyla taktiği çiziyorsun. Yedek oyuncuyla sahadaki oyuncuyu değiştirebiliyorsun. Takım ve kadro bilgisi API-Football'dan geliyor.

## Özellikler
- Takım arama ve seçme, iki takımı aynı sahada karşılaştırma
- Hazır dizilişler ve oyuncuları sürükle-bırak taşıma
- Ok, koşu çizgisi, çizgi, taralı bölge ve yazı araçları
- Yedek oyuncu değişikliği, oyuncu numarası ve ismini düzenleme
- LED ışıklı, cam yansımalı koyu tema

## Derleme
1. [API-Football](https://www.api-football.com) üzerinden ücretsiz bir API anahtarı al.
2. Proje klasöründe `api_key.txt` adında bir dosya oluştur, içine sadece anahtarı yaz. (Bu dosya `.gitignore` içinde, GitHub'a gitmez.)
3. `build_windows.bat` ile derle. Anahtar uygulamaya gömülür.
4. Kurulum dosyası `Installer/Output/HectorFutbol_Setup.exe` olarak çıkar.

`api_key.txt` yoksa uygulama `appsettings.json` içindeki `ApiFootballKey` alanını kullanır.

## Gereksinimler
- Windows 10/11 (64 bit)
- Microsoft WebView2 (kurulum sırasında gerekirse otomatik yüklenir)
