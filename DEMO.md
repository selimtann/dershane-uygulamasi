# Tarayıcı demosu

[Dershane demosunu aç](https://selimtann.github.io/dershane-uygulamasi/)

Giriş ekranından **Öğrenci**, **Veli** veya **Öğretmen** seçin. Her rol sentetik bir hesabı açar. Demo salt okunur ve kişisel öğrenci verisi içermez.

GitHub Pages sürümünde Django, örnek verileri geçici bir Microsoft SQL Server 2022 veritabanına ekler. GitHub Actions, doğrulanmış demo API yanıtlarını web derlemesiyle yayımlar. Tarayıcı bu yayımlanmış yanıtları kullanır. Projenin Django veritabanı motoru MSSQL’dir.

## Canlı MSSQL bağlantısı

Bu adımlar, tarayıcıdaki demo isteklerinin ayrı bir Django servisine ve canlı MSSQL veritabanına ulaşmasını sağlar. GitHub Pages arayüzü barındırır. [GitHub Pages belgeleri](https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages)

1. Azure Portal’da **ücretsiz teklifin** göründüğü ayrı bir Azure SQL Database oluşturun. Adı `dershane_demo` olmalı. Ücretsiz sınır dolduğunda **sonraki aya kadar otomatik duraklat** seçeneğini seçin. [Azure SQL ücretsiz teklif](https://learn.microsoft.com/en-us/azure/azure-sql/database/free-offer)
2. Render’da bu depoyu Blueprint olarak bağlayın ve **Free** planını kullanın. `DERSHANE_DB_HOST`, `DERSHANE_DB_USER` ve `DERSHANE_DB_PASSWORD` değerlerini Render’ın ortam değişkenlerinde tanımlayın. Veritabanı adresi `SUNUCU.database.windows.net` biçimindedir. Azure SQL güvenlik duvarına Render servisinin giden IP aralıklarını ekleyin. [Render ücretsiz plan](https://render.com/docs/free) · [Render giden IP aralıkları](https://render.com/docs/outbound-ip-addresses)
3. Render’daki `/health/` ve `/api/general-announcements/` adreslerini doğrulayın. Uygulama ilk açılışta demo şemasını ve sentetik kayıtları oluşturur. Ücretsiz servisler boşta duraklayabildiği için ilk istek gecikebilir.
4. GitHub’da **Settings → Secrets and variables → Actions → Variables** altında `DERSHANE_DEMO_API_URL` değişkenine HTTPS adresini ve sonuna `/api` ekini girin. **Build and test** iş akışını elle çalıştırın. Değişken kaldırılıp workflow yeniden çalıştırıldığında Pages sürümü yayımlanmış örnek veriye döner.

Canlı demo da salt okunurdur. Yönetim paneli, kayıt düzenleme, parola değiştirme ve e-posta yolları bu dağıtımda devreye alınmaz. Demo veritabanını kurum verilerinden ayrı tutun.
