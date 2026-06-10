#!/bin/bash
# ClipboardHelper - Kolay Kurulum Betiği

set -e

echo "🚀 ClipboardHelper Kurulumu Başlıyor..."

# Repo kök dizinini bul
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$DIR"

echo "📦 Arka plan servisi derleniyor..."
./build_helper.sh > /dev/null 2>&1

if [ ! -d "ClipboardHelper.app" ]; then
    echo "❌ Derleme başarısız oldu."
    exit 1
fi

echo "🔄 Yardımcı servis başlatılıyor..."
killall ClipboardHelper 2>/dev/null || true
open "ClipboardHelper.app"

echo ""
echo "✅ Kurulum Tamamlandı!"
echo ""
echo "⚠️  ÖNEMLİ: Eğer sistem erişilebilirlik izni isterse:"
echo "1. Açılan pencerede 'Sistem Ayarları'nı Aç' (Open System Settings) butonuna tıklayın."
echo "2. Listeden ClipboardHelper'ı bulup anahtarını aktif hale getirin."
echo "3. Eğer zaten aktifse, kapatıp tekrar açın."
echo ""
echo "Ardından Clipboard uygulamasında Otomatik Yapıştırma (Auto-Paste) özelliğini kullanabilirsiniz."
