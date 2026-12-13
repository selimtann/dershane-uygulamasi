# Dershane

Öğrenci, veli ve öğretmenlerin ders programlarını, çalışma görevlerini, duyuruları ve bildirimleri takip ettiği Flutter uygulaması. Django API, Microsoft SQL Server kullanır.

**[Tarayıcıda demoyu aç](https://selimtann.github.io/dershane-uygulamasi/)** · [Demo hesapları ve canlı MSSQL bağlantısı](DEMO.md)

| Klasör | İçerik |
| --- | --- |
| [dershane_app](dershane_app/) | Flutter uygulaması ve ekran testi |
| [dershane_proje/dershane](dershane_proje/dershane/) | Django API, yönetim paneli ve MSSQL migration’ları |

## Çalıştırma

[Kurulum kılavuzu](KURULUM.md), Windows’ta SQL Server bağlantısını, Django’yu, üç demo hesabını ve Flutter’ı adım adım açıklar. Django başladığında yönetim paneli `http://127.0.0.1:8000/admin/` adresindedir. Flutter web için `8080` portu kullanılır. Android emülatörü API’ye `10.0.2.2` üzerinden bağlanır.

## GitHub Actions

- **Django / MSSQL** geçici SQL Server 2022 örneğinde şemayı kurar ve API testlerini çalıştırır.
- **Flutter / Web** bağımlılıkları kilit dosyasından kurar, ekran testini yürütür ve web uygulamasını derler.
- **Publish GitHub Pages** varsayılan daldan tarayıcı demosunu yayımlar.
- Android debug APK’sı için **Actions → Build and test → Run workflow** adımında Android seçeneğini işaretleyin. İş tamamlandığında APK, iş akışının Artifacts bölümünden indirilebilir.

## Veri ve yayın

Yerel denemelerde demo hesaplarını kullanın. Mevcut uygulamanın rol bazlı API yetkilendirmesi ve parola saklama yapısı gerçek öğrenci verisiyle internete açılmadan önce güçlendirilmeli. SQL Server ve SMTP bağlantı bilgileri ortam değişkenleriyle sağlanır. Bu depoda demo ortamı için derleme ve test akışı bulunur.
