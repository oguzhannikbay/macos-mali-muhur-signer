# 🚀 macOS Mali Mühür / E-İmza (Desktop Signer) Çalıştırma Rehberi ve Çözüm Paketi

![macOS Uyumlu](https://img.shields.io/badge/macOS-Apple_Silicon_%7C_Intel-blue.svg)
![Lisans](https://img.shields.io/badge/Lisans-MIT-green.svg)

Türkiye'deki e-Fatura integratörlerinin (Trendyol, Logo, İzibiz, EDM, Sovos vb.) sunduğu **Desktop Signer / İmzalayıcı** uygulamaları genellikle *"Sadece Windows'ta çalışır"* denilerek macOS kullanıcılarını engellemektedir. 

Bu depoda, bugün keşfedip uyguladığımız **4 kritik teknik yöntemi (trick/hack)** açık kaynak olarak paylaşıyoruz.

---

### 🧠 Keşfedilen 4 Kritik Teknik Yöntem (Tricks)

#### 1️⃣ Yöntem: Java Mimari Çakışmasını Aşma (ARM64 vs x86_64)
* **Sorun:** Apple Silicon (M1/M2/M3) Mac'lerde varsayılan Java **ARM64** çalışır. Ancak TÜBİTAK'ın `libakisp11.dylib` sürücüsü **Intel (x86_64)** mimarisindedir. ARM64 Java bu dosyayı yükleyemez (`incompatible architecture (have x86_64, need arm64)`).
* **Çözüm:** `desktop-signer.jar` uygulamasını Rosetta 2 katmanı üzerinden **macOS x86_64 OpenJDK 21** ile çalıştırmak. Mimari %100 eşleşir ve kart okuma saniyeler içinde gerçekleşir.

#### 2️⃣ Yöntem: Çöken TÜBİTAK Kurulum Paketinden Sürücü Çıkarma
* **Sorun:** TÜBİTAK'ın Mac için dağıttığı `Akis Kart İzleme Aracı` kurulum paketi install4j hatası (`com.install4j.api.beans.UndefinedVariableException: installer:sys.windowsDir`) vererek çöker ve sürücüyü kurmaz.
* **Çözüm:** İndirilen `.app` paketi içerisindeki `0.dat` dosyasının aslında gizli bir **ZIP arşivi** olduğunu tespit ettik! `unzip` ile arşivden `.i4j_external_54/libakisp11.dylib` sürücüsünü doğrudan çıkarıp `/usr/local/lib/libakisp11.dylib` yoluna yerleştiriyoruz.

#### 3️⃣ Yöntem: Web Sitelerindeki "MacOS İle İşlem Yaptığınızı Fark Ettik" Engelini Aşma
* **Sorun:** İntegratör siteleri JavaScript tarafında `navigator.platform` (`MacIntel`) ve `navigator.userAgentData.platform` (`macOS`) sorgusu yaparak Mac kullanıcılarını engeller.
* **Çözüm:** [bypass-macos-check.user.js](./bypass-macos-check.user.js) Tampermonkey scripti ile sayfa yüklenmeden önce bu değerleri `Win32` ve `Windows` olarak taklit ediyoruz.

#### 4️⃣ Yöntem: 1 Tıkla Otomatik Kurulum ve Çift Tıklamalı Başlatıcı (.command)
* **Sorun:** Kullanıcıların karmaşık terminal komutlarıyla uğraşması.
* **Çözüm:** [install.sh](./install.sh) scripti tüm indirmeleri ve izinleri yapar. Masaüstünüze çift tıklayıp imzalayıcıyı başlatabileceğiniz `Mali_Muhur_Imzalayici.command` simgesi oluşturur.

---

### 🚀 Hızlı Kurulum (Tek Komut)

Terminal'i açıp aşağıdaki tek satırlık komutu yapıştırmanız yeterlidir:

```bash
curl -fsSL https://raw.githubusercontent.com/oguzhannikbay/macos-mali-muhur-signer/main/install.sh | bash
```

---

### 📋 Manuel Kullanım Adımları

#### 1. Başlatıcı Script (`imzalayici_baslat.command`)
Masaüstünüzdeki `desktop-signer` klasörünün içine şu içeriğe sahip `imzalayici_baslat.command` dosyasını koyun:

```bash
#!/bin/bash
cd "$(dirname "$0")"
echo "Mali Mühür Imzalayıcı macOS x86_64 Java ile başlatılıyor..."
export DYLD_LIBRARY_PATH="/usr/local/lib:$(pwd)"
/tmp/jdk21_x64/jdk-21.0.3+9/Contents/Home/bin/java --add-exports jdk.crypto.cryptoki/sun.security.pkcs11.wrapper=ALL-UNNAMED -jar desktop-signer.jar
```

#### 2. Tampermonkey Scripti Yükleme
Chrome tarayıcınıza **Tampermonkey** eklentisini kurun ve [bypass-macos-check.user.js](./bypass-macos-check.user.js) dosyasındaki koda yeni script olarak ekleyin.

---

### 🏢 Trendyol ve İntegratör Geliştiricileri İçin Not

İntegratör firmaları (Trendyol, Logo, EDM, Sovos vb.) `desktop-signer.jar` uygulamasını dağıtırken Mac kullanıcıları için sadece yukarıdaki **x86_64 Java başlatıcısını (scriptini)** paketlerine ekleyerek macOS desteğini **sıfır maliyetle** sunabilirler.

---

### 📜 Lisans
MIT License - Herkes tarafından özgürce kullanılabilir, geliştirilebilir ve dağıtılabilir.
