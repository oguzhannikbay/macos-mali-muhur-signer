#!/bin/bash
# ==============================================================================
# macOS Mali Mühür / E-İmza (Desktop Signer) Otomatik Kurulum ve Başlatma Scripti
# ==============================================================================

set -e

echo "🚀 macOS Mali Mühür Kurulumu Başlatılıyor..."

# 1. Klasör Tespiti
TARGET_DIR="$HOME/Desktop/desktop-signer"
if [ ! -d "$TARGET_DIR" ]; then
    echo "⚠️  $TARGET_DIR klasörü bulunamadı."
    if [ -d "$HOME/Downloads/desktop-signer" ]; then
        TARGET_DIR="$HOME/Downloads/desktop-signer"
    else
        echo "❌ desktop-signer klasörü Masaüstünüzde veya İndirilenler klasöründe bulunamadı."
        exit 1
    fi
fi

echo "📁 Hedef Klasör: $TARGET_DIR"

# 2. x86_64 Java 21 İndirme ve Hazırlama
JDK_DIR="/tmp/jdk21_x64/jdk-21.0.3+9/Contents/Home/bin/java"
if [ ! -f "$JDK_DIR" ]; then
    echo "📦 macOS x86_64 Java 21 indiriliyor..."
    mkdir -p /tmp/jdk21_x64
    curl -L "https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.3%2B9/OpenJDK21U-jdk_x64_mac_hotspot_21.0.3_9.tar.gz" -o /tmp/jdk21_mac_x64.tar.gz
    tar -xzf /tmp/jdk21_mac_x64.tar.gz -C /tmp/jdk21_x64
    rm -f /tmp/jdk21_mac_x64.tar.gz
fi

# 3. libakisp11.dylib Kontrolü ve Çıkarılması
mkdir -p /usr/local/lib
if [ ! -f "/usr/local/lib/libakisp11.dylib" ]; then
    AKIS_APP="/Applications/Akis Kart İzleme Aracı Kurulum programı.app/Contents/Resources/app/0.dat"
    if [ -f "$AKIS_APP" ]; then
        echo "🔧 Akis paketinden libakisp11.dylib çıkarılıyor..."
        unzip -o -j "$AKIS_APP" ".i4j_external_54/libakisp11.dylib" -d /usr/local/lib/ || true
    fi
fi

if [ -f "/usr/local/lib/libakisp11.dylib" ]; then
    cp "/usr/local/lib/libakisp11.dylib" "$TARGET_DIR/" 2>/dev/null || true
fi

# 4. Başlatıcı Script Oluşturma
LAUNCHER="$TARGET_DIR/imzalayici_baslat.command"
cat << 'EOF' > "$LAUNCHER"
#!/bin/bash
cd "$(dirname "$0")"
echo "Mali Mühür Imzalayıcı macOS x86_64 Java ile başlatılıyor..."
export DYLD_LIBRARY_PATH="/usr/local/lib:$(pwd)"
/tmp/jdk21_x64/jdk-21.0.3+9/Contents/Home/bin/java --add-exports jdk.crypto.cryptoki/sun.security.pkcs11.wrapper=ALL-UNNAMED -jar desktop-signer.jar
EOF

chmod +x "$LAUNCHER"

# Masaüstüne kolay erişim simgesi
cp "$LAUNCHER" "$HOME/Desktop/Mali_Muhur_Imzalayici.command" 2>/dev/null || true
chmod +x "$HOME/Desktop/Mali_Muhur_Imzalayici.command" 2>/dev/null || true

# 5. Servisi Başlatma
echo "⚡ Servis başlatılıyor..."
pkill -f "desktop-signer" || true
nohup "$LAUNCHER" > "$TARGET_DIR/logs/service.log" 2>&1 &

echo "✅ Kurulum tamamlandı!"
echo "📌 Masaüstünüzdeki 'Mali_Muhur_Imzalayici.command' dosyasına çift tıklayarak istediğiniz zaman başlatabilirsiniz."
