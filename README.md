 HECTOR FUTBOL - GERÇEK WINDOWS MASAÜSTÜ SÜRÜMÜ

BU SÜRÜMDE NE DEĞİŞTİ?
- Varsayılan tarayıcı açılmaz.
- Hector Futbol kendi Windows penceresinde çalışır (WinForms + Microsoft WebView2).
- API istekleri WebView2 içindeki istek yakalama katmanından C# HttpClient ile yapılır.
- Python, BAT, CMD, localhost sunucusu veya harici tarayıcı son kullanıcıdan istenmez.
- Başarılı API GET cevapları 20 dakika bellekte önbelleğe alınır; günlük kotayı azaltır.
- Inno Setup kurulumunda Microsoft WebView2 Evergreen Runtime otomatik kurulur/onarılır.

GELİŞTİRİCİ İÇİN DERLEME
1) Windows geliştirme bilgisayarına .NET 8 SDK ve Inno Setup 6 kur.
2) Bu klasörde build_windows.bat dosyasını çalıştır.
3) Derleme bitince Installer\HectorFutbol.iss dosyasını Inno Setup Compiler ile aç.
4) Compile yap. Installer\Output\HectorFutbol_Setup.exe oluşur.

SON KULLANICI
Sadece HectorFutbol_Setup.exe kurar. Masaüstü kısayolundan Hector Futbol'u açar.
Tarayıcı, Python, CMD veya .NET Desktop Runtime kurması gerekmez.
WebView2 Runtime kurulum sırasında Microsoft'tan otomatik indirilir. Kurulum için internet gerekir.

API ANAHTARI GÜVENLİĞİ
appsettings.json içindeki anahtar uygulama klasöründedir. Bu, HTML/JavaScript kaynak koduna gömülü değildir;
ancak dağıtılan her masaüstü uygulamasındaki anahtar teknik olarak çıkarılabilir. Bu nedenle:
- Sohbette paylaşılan anahtarı API-Football panelinden yenileyin.
- Yeni anahtarı appsettings.json içindeki ApiFootballKey alanına yazın.
- Daha güçlü koruma için ileride API anahtarını merkezi bir sunucu üzerinden saklayın.

ÖNEMLİ
Bu ortamda Windows/.NET SDK bulunmadığından burada Windows EXE veya Setup.exe derlenmedi.
Kaynak proje, derleme betiği ve Inno Setup betiği hazırlandı. Gerçek Setup.exe, Windows'ta build_windows.bat
ve ardından Inno Setup Compile ile oluşturulur.

TEKNIK NOT: Uygulama artık 127.0.0.1 üzerinde port açmaz. WebView2 sanal host eşlemesi (https://hector.local) kullanır; kullanıcıya tarayıcı penceresi gösterilmez.


HECTOR FUTBOL 1.2.0 - YENİ ÖZELLİKLER
- Koyu antrasit / zümrüt / altın renkli, göz yormayan arayüz.
- Açılışta HECTOR TAKTİK karşılama ekranı.
- Sezon seçimi ile API-Football üzerinden o sezona ait tüm ligleri listeleme.
- Ülke ve lig adına göre yerel arama/filtreleme.
- Seçilen ligin takımlarını getirme ve Takım 1 / Takım 2 olarak ekleme.
- Takım kadrosu, forma numarası, pozisyon ve mevcut API oyuncu fotoğrafı verisini yükleme.
- Lig listesi bir defa yüklenir; lig takımları aynı oturumda önbelleğe alınır.

KULLANIM
1) Uygulamada "Tüm ligleri getir" düğmesine bas.
2) Sezonu, ülkeyi veya lig adını seç/ara.
3) Lig seçip "Takımları listele" düğmesine bas.
4) Takım seçip "Takım 1'e ekle" veya "Takım 2'ye ekle" düğmesine bas.
5) API'nin oyuncu fotoğrafı sunduğu kadrolarda fotoğraf modu otomatik açılır.

NOT
API-Football ücretsiz planının günlük istek kotası vardır. Tüm ligleri listelemek bir API isteği, seçilen her lig için takım listesi ve her eklenen takım için kadro isteği tüketir. Kullanılabilir sezonlar ve ligler API hesabının planına göre değişebilir.


HECTOR FUTBOL 1.2.1 - DERLEME / SETUP YOL DÜZELTMESİ
- build_windows.bat artık proje klasörünü kendisi bulur ve publish klasörünü mutlak yol ile oluşturur.
- .NET 8 SDK yoksa açık hata verir; yalnızca Runtime yeterli değildir.
- Publish sonrası HectorFutbol.exe dosyasını kontrol eder.
- Bilgisayarda Inno Setup Compiler bulunursa Setup.exe'yi otomatik üretir.
- HectorFutbol.iss, publish ve InstallWebView2.ps1 dosyalarını betiğin kendi konumuna göre mutlak yoldan alır.

KULLANIM
ZIP'i çıkarın. HectorFutbol_WindowsApp klasörüne girip build_windows.bat dosyasını çalıştırın.
Başarılı olursa Setup dosyası Installer\Output\HectorFutbol_Setup.exe konumunda oluşur.
