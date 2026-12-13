# Dershane uygulaması kurulumu

Uygulama iki parçadan oluşur. `dershane_app` Flutter arayüzüdür. `dershane_proje/dershane` Django API’sidir ve **Microsoft SQL Server (MSSQL)** kullanır. Git deposunu klonlayın veya kaynak ZIP’ini çıkarın. Windows’ta kısa bir dizin yolu kullanın. Örnek konum `C:\dev\dershane`.

## 1. Kurulacak yazılımlar

| Yazılım | Kullanım |
| --- | --- |
| Python 3.12 x64 | Django ve Python bağımlılıkları. [Windows indirmeleri](https://www.python.org/downloads/windows/) |
| SQL Server Express veya Developer | MSSQL veritabanı. Yeni kurulum için SQL Server 2025 Express kullanabilirsiniz. Mevcut SQL Server 2022 örneğiniz de uygundur. [SQL Server indirmeleri](https://www.microsoft.com/en/sql-server/sql-server-downloads) |
| Microsoft ODBC Driver 18 for SQL Server x64 | Django’nun SQL Server bağlantısı. [ODBC Driver indirmeleri](https://learn.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server) |
| Flutter SDK 3.35.4 ve Git | Projenin ilk hazırlandığı Flutter sürümü. Dart 3.9.2 Flutter ile gelir. Flutter’ın `bin` klasörünü PATH’e ekleyin. [Flutter SDK arşivi](https://docs.flutter.dev/install/archive) |
| Chrome veya Edge | Tarayıcıda denemek için ikisinden biri yeterli. [Flutter web kurulumu](https://docs.flutter.dev/platform-integration/web/setup) |
| Android Studio, Android SDK ve JDK 17 | Android’de çalıştıracaksanız gerekli. Android Studio’dan emülatör ve platform araçlarını kurun. [Flutter Android kurulumu](https://docs.flutter.dev/platform-integration/android/setup) |

SSMS, veritabanını oluşturmayı ve kontrol etmeyi kolaylaştırır. [SSMS kurulumu](https://learn.microsoft.com/ssms/install/install)

## 2. MSSQL veritabanı

1. Yerelde ilk kurulum yapıyorsanız SQL Server Configuration Manager’da ilgili örneğin **TCP/IP** protokolünü etkinleştirin, kullanılabilir bir TCP portu belirleyin ve SQL Server hizmetini yeniden başlatın. Örnek komutlar port `1433` kullanır. Named instance’larda port farklı olabilir.
2. SSMS ile örneğe bağlanın. Yeni kurulumda aşağıdaki sorguyu yetkili bir hesapla çalıştırın. Mevcut veriniz varsa önce yedek alın ve uygulamanın ayarlarında mevcut veritabanını seçin.

```sql
IF DB_ID(N'dershane_db') IS NULL
    CREATE DATABASE [dershane_db];
```

3. Uygulamayı çalıştıran Windows hesabına bu veritabanında erişim ve migration için şema değişikliği yetkisi verin. Uygulama varsayılan olarak Windows kimlik doğrulaması kullanır. SQL Server kullanıcı adıyla bağlanıyorsanız bu kullanıcıyı veritabanına eşleyin ve aşağıdaki PowerShell değişkenlerine girin.

## 3. Django API

PowerShell’i `dershane_proje\dershane` klasöründe açın. Bu klasörde `manage.py` ile `requirements.txt` bulunur.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt

$env:DERSHANE_DB_HOST = 'localhost'
$env:DERSHANE_DB_PORT = '1433'
$env:DERSHANE_DB_NAME = 'dershane_db'
$env:DERSHANE_DB_DRIVER = 'ODBC Driver 18 for SQL Server'

# Yerel geliştirme sunucunuz kendinden imzalı sertifika kullanıyorsa.
$env:DERSHANE_DB_EXTRA_PARAMS = 'TrustServerCertificate=yes'
```

SQL Server kimlik doğrulaması kullanıyorsanız aynı terminalde aşağıdakileri de ayarlayın. Yerel Windows kimlik doğrulamasında bu iki değişkeni boş bırakın.

```powershell
$env:DERSHANE_DB_USER = 'sql_kullanici_adiniz'
$env:DERSHANE_DB_PASSWORD = [System.Net.NetworkCredential]::new('', (Read-Host 'SQL parolası' -AsSecureString)).Password
```

Özel port veya ODBC 17 kullanıyorsanız ilgili değeri kendi kurulumunuza göre değiştirin. Geçerli sertifikası olan sunucularda `TrustServerCertificate=yes` ayarını kaldırın. PowerShell’de ayarlanan değişkenler o terminal oturumu için geçerlidir.

```powershell
.\.venv\Scripts\python.exe -c "import pyodbc; print(pyodbc.drivers())"
.\.venv\Scripts\python.exe manage.py shell -c "from django.db import connection; c=connection.cursor(); c.execute('SELECT DB_NAME()'); print(c.fetchone()[0])"
.\.venv\Scripts\python.exe manage.py migrate
.\.venv\Scripts\python.exe manage.py createsuperuser
.\.venv\Scripts\python.exe manage.py demo_verisi
.\.venv\Scripts\python.exe manage.py runserver 127.0.0.1:8000
```

`demo_verisi` komutu isteğe bağlıdır. Öğretmen, öğrenci ve veli için bağlantılı örnek hesaplar açıp ilk şifrelerini terminalde gösterir. Mevcut demo şifrelerini değiştirmez. Django yönetici hesabı ile [yönetim paneline](http://127.0.0.1:8000/admin/) girilir. Flutter’da demo hesapları veya panelde oluşturduğunuz öğretmen, veli ve öğrenci hesapları kullanılır.

SQL Server sürücüsü listede yoksa ODBC kurulumunu kontrol edin. Bağlantı zaman aşımında hizmeti, TCP/IP’yi ve portu kontrol edin. `Login failed` hatasında oturumu açan hesabın ilgili veritabanındaki yetkisini kontrol edin. Migration 0007 çakışan çalışma görevleri bildirirse mevcut veriyi yedekleyip aynı program, başlangıç tarihi ve konuya sahip kayıtları inceleyin. Migration kayıt silmez.

## 4. Flutter

Django terminali açıkken ikinci bir PowerShell penceresi açın. `dershane_app` klasörüne geçin.

```powershell
flutter --version
flutter pub get
flutter test
```

**Tarayıcı**

```powershell
flutter run -d chrome --web-hostname 127.0.0.1 --web-port 8080
```

Edge için `-d edge` kullanın. Flutter tarayıcıda varsayılan olarak `http://127.0.0.1:8000/api` adresine bağlanır. Başka bir web portu kullanırsanız Django terminalinde `DERSHANE_CORS_ORIGINS` değişkenini tarayıcının tam adresine ayarlayın ve Django’yu yeniden başlatın.

**Android emülatörü**

Android Studio’dan emülatörü açın. İlk Android kurulumunda `flutter doctor --android-licenses` ve `flutter doctor -v` komutlarıyla SDK bileşenlerini kontrol edin.

```powershell
flutter devices
flutter run -d emulator-5554
```

`emulator-5554` yerine cihaz listesindeki kimliği yazın. Emülatörün varsayılan API adresi `http://10.0.2.2:8000/api`.

USB hata ayıklaması açık fiziksel Android cihazında Android SDK Platform-Tools içindeki `adb` ile `adb reverse tcp:8000 tcp:8000` çalıştırıp Flutter’a API adresini açıkça verin.

```powershell
flutter run -d CIHAZ_KIMLIGI --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

Yerel Android debug APK’sı üretmek için `flutter build apk --debug` kullanın. Çıktı `build\app\outputs\flutter-apk\app-debug.apk` altında oluşur. APK, derlendiği API adresine ulaşabileceği bir emülatör veya USB bağlantısı gerektirir.

## 5. İsteğe bağlı e-posta ve hatırlatma

SMTP ayarı verilmediğinde geliştirme e-postaları Django terminalinde görünür. E-posta sunucunuz hazırsa Django’yu başlatmadan önce `DERSHANE_SMTP_HOST`, `DERSHANE_SMTP_PORT`, `DERSHANE_SMTP_USER`, `DERSHANE_SMTP_PASSWORD` ve gerekiyorsa `DERSHANE_FROM_EMAIL` değişkenlerini ayarlayın. 587/STARTTLS için varsayılan ayar yeterlidir. 465/SSL için PowerShell’de `$env:DERSHANE_SMTP_SSL = '1'` kullanın.

Ödeme vadelerini yönetim panelindeki **Ödemeler** bölümüne girin. `.\.venv\Scripts\python.exe manage.py odeme_hatirlat` komutu bugün, 3 gün veya 7 gün sonra vadesi gelen ödenmemiş kayıtlar için veliye bildirim hazırlar. Komut elle çalışır ve aynı gün tekrar çalıştırılırsa e-postalar tekrar işlenir.

## Yapılanlar ve doğrulama

- MSSQL bağlantısı ortam değişkenlerine taşındı. Python bağımlılık listesi, demo hesap komutu ve Flutter API adresi ayarı eklendi.
- Flutter’daki giriş ekranı, Android bağlantı izinleri ve giriş ekranı testi güncellendi. Android’de resmi Gradle 8.12 başlatıcısı ve daha küçük ikili Gradle dağıtımı kullanılıyor. Genel duyurular yönetim paneline ve API’ye bağlandı. Eksik ödeme modeli ve veritabanı migration’ı eklendi. Çalışma programı PDF’i, görevler kaydedildikten sonra e-postaya ekleniyor. Öğrencinin çalışma bildirimleri mevcut çalışma ekranını açıyor.
- Eski derleme çıktıları, APK’lar, makineye özel ayarlar, Linux Python sanal ortamı ve üretilmiş PDF yeni arşivlere alınmadı. Kaynak ZIP’lerde veritabanı yedeği bulunmadı. Önceki kayıtlarınızı kullanmak için mevcut SQL Server veritabanınıza bağlanmanız gerekir.
- Kaynakta bulunan SQL ve SMTP parolaları paketlerden çıkarıldı. Bu parolalar gerçek hesaplarda kullanıldıysa değiştirin. Uygulamanın mevcut API yetkilendirmesi yerel geliştirmeye uygun. İnternete açmadan veya gerçek öğrenci verisi kullanmadan önce rol denetimleri ve parola saklama biçimi güçlendirilmeli.
- Resmi Python paketleri indirildi ve kuruldu. Proje ayarlarıyla Django sistem denetimi geçti. Migration’lar, üç rolün girişi, yönetim paneli, CORS, duyurular, PDF eki ve ödeme hatırlatmaları geçici test veritabanında doğrulandı.
- Flutter kaynaklarındaki dosya ve bağımlılık referansları, logo yolu ve Android manifestleri denetlendi. Flutter SDK indirmesi zaman aşımına uğradığı için derleme ve ekran testi bu ortamda tamamlanamadı.
- Bu ortamda Microsoft ODBC Driver 18 ve çalışan bir SQL Server örneği bulunamadığından canlı MSSQL bağlantısı doğrulanamadı.

GitHub Actions, Django testlerini geçici bir MSSQL örneğinde çalıştıracak şekilde yapılandırılmıştır. Yerel SQL Server’da `manage.py test --noinput` çalıştırmak için test hesabının geçici bir veritabanı oluşturma ve silme yetkisi gerekir. Flutter iş akışı web derlemesini alır ve ekran testini çalıştırır. Android debug APK’sı manuel iş akışıyla oluşturulur.
