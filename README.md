# KamSRT - iOS Kamera SRT Streaming

iPhone/iPad kamerasından görüntüyü SRT protokolü ile OBS Studio'ya aktaran iOS uygulaması.

## Özellikler

- 📹 iPhone/iPad kamerasından canlı video yakalama
- 🎥 H.264 video encoding
- 📡 SRT protokolü ile streaming
- 🔄 Ön/arka kamera değiştirme
- 📱 Modern SwiftUI arayüzü

## Gereksinimler

- iOS 15.0 veya üzeri
- Xcode 14.0 veya üzeri
- Swift 5.0+
- iPhone/iPad cihazı (Simulator'da kamera çalışmaz)

## Kurulum

### 1. Projeyi Xcode'da Açın

```bash
open kamsrt.xcodeproj
```

### 2. Development Team Ayarlayın

1. Xcode'da projeyi açın
2. Project Navigator'da proje adına tıklayın
3. "Signing & Capabilities" sekmesine gidin
4. "Team" altında kendi Apple Developer hesabınızı seçin
5. Bundle Identifier'ı benzersiz bir değere değiştirin (örn: `com.yourname.kamsrt`)

### 3. OBS Studio'yu Hazırlayın

OBS Studio'da SRT stream almak için:

1. OBS Studio'yu açın
2. "Settings" > "Stream" bölümüne gidin
3. "Service" olarak "Custom..." seçin
4. "Server" alanına: `srt://YOUR_IP_ADDRESS:6000` formatında girin
5. Veya OBS'de "Sources" > "Add" > "Media Source" ekleyip SRT URL'i girin

**Not:** Şu anda uygulama temel TCP bağlantısı kullanıyor. Gerçek SRT protokolü için libSRT entegrasyonu gereklidir (aşağıya bakın).

### 4. Uygulamayı Çalıştırın

1. iPhone/iPad'inizi Mac'inize bağlayın
2. Xcode'da cihazınızı seçin
3. ▶️ (Play) butonuna tıklayın veya `Cmd+R` tuşlarına basın
4. İlk çalıştırmada kamera izni isteyecektir - "Allow" seçin

## Kullanım

1. Uygulamayı açın
2. OBS'inizin çalıştığı bilgisayarın IP adresini girin
3. Port numarasını girin (varsayılan: 6000)
4. ▶️ (Play) butonuna tıklayarak streaming'i başlatın
5. 🔄 (Rotate) butonu ile ön/arka kamera arasında geçiş yapın
6. ⏹️ (Stop) butonu ile streaming'i durdurun

## SRT Protokolü Entegrasyonu

**Önemli:** Şu anda uygulama temel TCP bağlantısı kullanıyor. Gerçek SRT protokolü için libSRT kütüphanesinin entegre edilmesi gerekiyor.

### libSRT Entegrasyonu İçin:

1. **libSRT'yi iOS için derleyin** veya hazır framework kullanın
2. **SRTStreamer.swift** dosyasını güncelleyerek libSRT API'lerini kullanın
3. Alternatif olarak **FFmpeg** ile SRT desteği ekleyebilirsiniz

### libSRT Kullanımı Örneği:

```swift
// SRTStreamer.swift içinde libSRT kullanımı
import libSRT

// SRT socket oluşturma
let socket = srt_create_socket()
srt_bind(socket, ...)
srt_connect(socket, ...)

// Veri gönderme
srt_send(socket, data, size)
```

## Proje Yapısı

```
kamsrt/
├── AppDelegate.swift          # Uygulama delegate
├── SceneDelegate.swift        # Scene yönetimi
├── ContentView.swift          # Ana UI (SwiftUI)
├── CameraManager.swift        # Kamera yakalama yönetimi
├── VideoEncoder.swift         # H.264 video encoding
├── SRTStreamer.swift         # SRT streaming (libSRT entegrasyonu gerekli)
├── Info.plist                # Uygulama ayarları ve izinler
└── Assets.xcassets/          # Görseller ve ikonlar
```

## Teknik Detaylar

- **Kamera Yakalama:** AVFoundation framework kullanılarak gerçekleştirilir
- **Video Encoding:** VideoToolbox framework ile H.264 encoding yapılır
- **Streaming:** Şu anda temel TCP bağlantısı kullanılıyor, libSRT entegrasyonu gerekli
- **UI:** SwiftUI ile modern, responsive arayüz

## Bilinen Sınırlamalar

1. **SRT Protokolü:** Şu anda gerçek SRT protokolü yerine temel TCP kullanılıyor. libSRT entegrasyonu gereklidir.
2. **Simulator:** iOS Simulator'da kamera çalışmaz, gerçek cihaz gerekir.
3. **Network:** OBS ve iPhone aynı ağda olmalıdır (veya port forwarding yapılmalıdır).

## Geliştirme

### libSRT Entegrasyonu İçin Adımlar:

1. libSRT kaynak kodunu indirin: https://github.com/Haivision/srt
2. iOS için derleyin veya CocoaPods/Swift Package Manager ile ekleyin
3. `SRTStreamer.swift` dosyasını güncelleyin
4. Bridging header oluşturun (Objective-C++ gerekirse)

### FFmpeg Alternatifi:

FFmpeg'i SRT desteği ile derleyip kullanabilirsiniz:
- FFmpeg iOS build script'leri mevcuttur
- FFmpeg wrapper kütüphaneleri kullanılabilir

## Lisans

Bu proje açık kaynaklıdır ve özgürce kullanılabilir.

## Katkıda Bulunma

Pull request'ler memnuniyetle karşılanır. Büyük değişiklikler için önce bir issue açarak neyi değiştirmek istediğinizi tartışın.

## Destek

Sorunlar için GitHub Issues kullanın.
