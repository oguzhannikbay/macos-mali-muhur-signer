# macOS Mali Mühür / E-İmza (Desktop Signer) Çalıştırma Rehberi ve Çözüm Paketi

![macOS Uyumlu](https://img.shields.io/badge/macOS-Apple_Silicon_%7C_Intel-blue.svg)
![Lisans](https://img.shields.io/badge/Lisans-MIT-green.svg)

Türkiye'deki e-Fatura integratörlerinin (Trendyol, Logo, İzibiz, EDM, Sovos vb.) sunduğu **Desktop Signer / İmzalayıcı** uygulamaları genellikle *"Sadece Windows'ta çalışır"* denilerek macOS kullanıcılarını engellemektedir. 

Bu depoda, macOS (M1/M2/M3 Apple Silicon ve Intel) bilgisayarlarda Mali Mühür imzalayıcısının sorunsuz çalıştırılmasını sağlayan mimari çözüm ve otomasyon araçları sunulmaktadır.

---

### 🧠 Teknik Sorun Neden Kaynaklanıyordu?

1. **Mimari Çakışması (ARM64 vs x86_64):** Apple Silicon (M1/M2/M3) Mac'lerde varsayılan Java **ARM64** olarak çalışır. Ancak TÜBİTAK'ın sunduğu `libakisp11.dylib` (AKİS e-imza kütüphanesi) **x86_64 (Intel)** mimarisindedir. ARM64 Java, Intel dylib kütüphanesini yükleyemez (`incompatible architecture`).
2. **Kurulum Programı Hatası:** TÜBİTAK'ın `Akis Kart İzleme Aracı` Mac installer paketi install4j hatası (`sys.windowsDir`) nedeniyle kurulum sırasında çökmektedir.
3. **Web Sitesi İşletim Sistemi Engeli:** İntegratör web siteleri tarayıcıdaki `navigator.platform` değerine bakarak Mac kullanıcılarına *"MacOS ile İşlem Yaptığınızı Fark Ettik"* engeli çıkarır.

---

### 💡 Çözüm Nasıl Çalışır?

* **x86_64 Java Çalıştırıcısı:** `desktop-signer.jar` uygulaması Rosetta 2 katmanı üzerinden **x86_64 Java 21** ile çalıştırılır. Böylece TÜBİTAK'ın `libakisp11.dylib` kütüphanesi %100 mimari uyumuyla açılır.
* **Otomatik Kütüphane Çıkarıcı:** Gerekli `.dylib` dosyaları otomatik sistem yoluna (`/usr/local/lib/`) yerleştirilir.
* **Tampermonkey Bypass Scripti:** Web sitelerindeki macOS engeli 1 tıkla aşılır.

---

### 🚀 Hızlı Kurulum (Tek Komut)

Terminal'i açıp aşağıdaki komutu çalıştırarak tüm kurulumu otomatize edebilirsiniz:

```bash
curl -fsSL https://raw.githubusercontent.com/oguzhannikbay/macos-mali-muhur-signer/main/install.sh | bash
```

---

### 📋 Manuel Kurulum Adımları

#### 1. Başlatıcı Script Oluşturma
Masaüstünüzdeki `desktop-signer` klasörü içine `imzalayici_baslat.command` adında bir dosya oluşturup içine şu kodları yazın ve `chmod +x` izni verin:

```bash
#!/bin/bash
cd "$(dirname "$0")"
echo "Mali Mühür Imzalayıcı macOS x86_64 Java ile başlatılıyor..."
export DYLD_LIBRARY_PATH="/usr/local/lib:$(pwd)"
/tmp/jdk21_x64/jdk-21.0.3+9/Contents/Home/bin/java --add-exports jdk.crypto.cryptoki/sun.security.pkcs11.wrapper=ALL-UNNAMED -jar desktop-signer.jar
```

#### 2. Web Sitesi macOS Engelini Bypass Etme
Web sitelerindeki kırmızı macOS uyarısını aşmak için Chrome'a **Tampermonkey** eklentisini kurun ve [bypass-macos-check.user.js](./bypass-macos-check.user.js) scriptini ekleyin.

---

### 🤝 Trendyol / İntegratör Geliştiricileri İçin Not

İntegratör firmaları `desktop-signer.jar` uygulamasını dağıtırken Mac kullanıcıları için sadece yukarıdaki x86_64 Java başlatıcısını (scriptini) pakete ekleyerek macOS desteğini sıfır maliyetle sunabilirler.

---

### 📜 Lisans
MIT License - Serbestçe kullanılabilir ve dağıtılabilir.
