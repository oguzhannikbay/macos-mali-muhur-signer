# 🚀 macOS Mali Mühür / E-İmza (Desktop Signer) Çalıştırma Rehberi ve Çözüm Paketi

![macOS Uyumlu](https://img.shields.io/badge/macOS-Apple_Silicon_%7C_Intel-blue.svg)
![Lisans](https://img.shields.io/badge/Lisans-MIT-green.svg)

Türkiye'deki e-Fatura integratörlerinin (Trendyol, Logo, İzibiz, EDM, Sovos vb.) sunduğu **Desktop Signer / İmzalayıcı** uygulamaları genellikle *"Sadece Windows'ta çalışır"* denilerek macOS kullanıcılarını engellemektedir. 

Bu depoda, macOS (M1/M2/M3 Apple Silicon ve Intel) bilgisayarlarda Mali Mühür imzalayıcısının sorunsuz çalıştırılmasını sağlayan mimari çözüm ve otomasyon araçları sunulmaktadır.

---

### 📢 Trendyol / İntegratör Geliştiricileri İçin Önemli Not & Çağrı

> [!IMPORTANT]
> **CrossOver Neden Kullanıldı?**
> Bu projede CrossOver **kesinlikle imzalama işlemi veya sürücüler için değil**, yalnızca Trendyol / İntegratör web sitesindeki yapay **"MacOS ile İşlem Yaptığınızı Fark Ettik"** tarayıcı engelini aşmak için geçici bir çözüm (workaround) olarak kullanılmıştır.
> 
> **Mac Kullanıcılarının Aslında CrossOver'a Hiç İhtiyacı Yoktur!**
> İmzalayıcı motorumuz (`desktop-signer.jar`) ve TÜBİTAK Mali Mühür USB sürücüleri (`libakisp11.dylib`) macOS üzerinde **%100 YEREL (NATIVE)** olarak çalışmakta ve yerel `http://localhost:9898` portunu dinlemektedir.
> 
> **Trendyol Tarafında Yapılması Gereken Tek Şey:**
> Web sitenizdeki Mac tarayıcı kontrolünü (User-Agent / `navigator.platform` / WebGL engelini) kaldırdığınız anda, Mac kullanıcıları CrossOver'a **HİÇBİR İHTİYAÇ DUYMADAN** kendi yerel Mac Chrome veya Safari tarayıcılarından doğrudan 1 saniyede aktivasyon yapabileceklerdir.

---

### 🧠 Keşfedilen 3 Kritik Yöntem ve Çalışma Mantığı

#### 1️⃣ Yöntem: Java Mimari Çakışmasını Aşma (ARM64 vs x86_64)
* **Sorun:** Apple Silicon (M1/M2/M3) Mac'lerde varsayılan Java **ARM64** çalışır. Ancak TÜBİTAK'ın `libakisp11.dylib` sürücüsü **Intel (x86_64)** mimarisindedir. ARM64 Java bu dosyayı yükleyemez (`incompatible architecture (have x86_64, need arm64)`).
* **Çözüm:** `desktop-signer.jar` uygulamasını Rosetta 2 katmanı üzerinden **macOS x86_64 OpenJDK 21** ile çalıştırmak. Mimari %100 eşleşir ve kart okuma yerel olarak saniyeler içinde gerçekleşir.

#### 2️⃣ Yöntem: Çöken TÜBİTAK Kurulum Paketinden Sürücü Çıkarma
* **Sorun:** TÜBİTAK'ın Mac için dağıttığı `Akis Kart İzleme Aracı` kurulum paketi install4j hatası (`com.install4j.api.beans.UndefinedVariableException: installer:sys.windowsDir`) vererek çöker ve sürücüyü kurmaz.
* **Çözüm:** İndirilen `.app` paketi içerisindeki `0.dat` dosyasının aslında gizli bir **ZIP arşivi** olduğunu tespit ettik! `unzip` ile arşivden `.i4j_external_54/libakisp11.dylib` sürücüsünü doğrudan çıkarıp `/usr/local/lib/libakisp11.dylib` yoluna yerleştiriyoruz.

#### 3️⃣ Yöntem: Web Sitenin Yapay Engeli İçin Geçici Geçiş (CrossOver Workaround)
* **Sorun:** Web sitesi Mac tarayıcılarını engellediği için işlem yapılmasına izin vermez.
* **Geçici Çözüm:** Sadece web sitesinin engelini aşmak için siteyi CrossOver içerisindeki sanal Windows tarayıcısından açıyoruz. Butona basıldığında CrossOver ağ üzerinden Mac'inizde %100 yerel olarak çalışan `desktop-signer` (`http://localhost:9898`) servisine bağlanır ve imzalamayı tamamlar.

---

### 🚀 Hızlı Kurulum (Tek Komut)

Terminal'i açıp aşağıdaki tek satırlık komutu yapıştırmanız yeterlidir:

```bash
curl -fsSL https://raw.githubusercontent.com/oguzhannikbay/macos-mali-muhur-signer/main/install.sh | bash
```

---

### 📋 Kullanım Adımları

#### 1. İmzalayıcıyı Başlatma
Masaüstünüzdeki `Mali_Muhur_Imzalayici.command` simgesine çift tıklayarak imzalayıcı servisini başlatın (`localhost:9898` portu dinlemeye başlayacaktır).

#### 2. Aktivasyon/Başvuru Sitingizdeki Engeli Aşma
Trendyol / İntegratör web sitenizdeki Mac engeli kaldırılana kadar geçici olarak CrossOver içindeki Windows tarayıcısından başvuru sitenize girip işleminizi tamamlayabilirsiniz.

---

### 📜 Lisans
MIT License - Herkes tarafından özgürce kullanılabilir, geliştirilebilir ve dağıtılabilir.
