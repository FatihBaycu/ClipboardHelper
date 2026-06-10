# Clipboard Auto-Paste Helper

Clipboard uygulaması App Store kuralları (App Sandbox) gereği, doğrudan sistem genelinde yapıştırma (Cmd+V) simülasyonu yapamaz. Bu engeli aşmak ve tam bir kullanıcı deneyimi sunmak için bu "Helper" (Yardımcı) uygulamayı geliştirdik.

## 🚀 Hızlı Kurulum

Terminal'i açın ve aşağıdaki komutu yapıştırın:

```bash
cd ClipboardHelper && ./install.sh
```

*(Veya `ClipboardHelper` klasörüne gidip `install.sh` dosyasına çift tıklayarak çalıştırabilirsiniz.)*

### 🔒 İzinlerin Verilmesi

macOS güvenlik politikaları gereği, Helper uygulamasının arka planda klavye kısayolu (Cmd+V) gönderebilmesi için **Erişilebilirlik (Accessibility)** iznine ihtiyacı vardır.

1. Script çalıştıktan sonra ekrana bir izin uyarısı gelirse, **"Sistem Ayarlarını Aç"** (Open System Settings) butonuna tıklayın.
2. Listede `ClipboardHelper` uygulamasını bulun ve yanındaki anahtarı **açık** konuma getirin.
3. Eğer ClipboardHelper listede yoksa, alt kısımdaki **`+`** butonuna tıklayarak uygulamayı manuel olarak ekleyebilirsiniz (`ClipboardHelper/ClipboardHelper.app`).

## 🛠️ Sorun Giderme (Troubleshooting)

Eğer izin verdiğiniz halde yapıştırma işlemi çalışmıyorsa (örneğin uygulamayı güncellediyseniz), macOS eski izni askıya almış olabilir. Çözüm çok basittir:

1. Terminal'i açın ve izni sıfırlayın:
   ```bash
   tccutil reset Accessibility fatih.baycu.ClipboardHelper
   ```
2. Sistem Ayarları > Gizlilik ve Güvenlik > Erişilebilirlik sekmesine gidin.
3. Listeden `ClipboardHelper`'ı seçip **`-` (eksi)** butonuna basarak silin.
4. Terminal'den `install.sh` betiğini tekrar çalıştırın ve izni en baştan verin.

## 📦 Dağıtım

Bu klasör (`ClipboardHelper.app`) bağımsız bir uygulamadır. Sadece bu klasörü bir ZIP dosyası haline getirip Github Releases veya kendi web siteniz üzerinden kullanıcılarınıza sunabilirsiniz. 
Kullanıcılarınız, uygulamayı açıp Erişilebilirlik iznini vererek Sandbox kısıtlamasına takılmadan tüm özellikleri kullanabilirler.
