# KamSRT - iOS Kamera SRT Streaming

iPhone/iPad kamerasından görüntüyü SRT protokolü ile OBS Studio'ya aktaran iOS uygulaması.

## Özellikler

- 📹 iPhone/iPad kamerasından canlı video yakalama
- 🎥 H.264 video encoding (HaishinKit ile)
- 📡 SRT protokolü ile streaming (HaishinKit ile)
- 🔄 Ön/arka kamera değiştirme
- 📱 Modern SwiftUI arayüzü

## Gereksinimler

- iOS 15.0 veya üzeri
- Xcode 14.0 veya üzeri
- Swift 5.0+
- CocoaPods veya Swift Package Manager
- iPhone/iPad cihazı (Simulator'da kamera çalışmaz)

## Kurulum

### 1. Bağımlılıkları Yükleyin

#### CocoaPods Kullanarak (Önerilen):

```bash
# CocoaPods yüklü değilse önce yükleyin
sudo gem install cocoapods

# Pod'ları yükleyin
pod install

# Artık .xcworkspace dosyasını açın (xcodeproj değil!)
open kamsrt.xcworkspace
```

#### Swift Package Manager Kullanarak:

1. Xcode'da projeyi açın
2. File > Add Packages... menüsüne gidin
3. Şu URL'yi ekleyin: `https://github.com/shogo4405/HaishinKit.swift.git`
4. Version: `1.4.0` veya üzeri seçin
5. "Add to Project: kamsrt" seçin

### 2. Projeyi Xcode'da Açın

**CocoaPods kullanıyorsanız:**
```bash
open kamsrt.xcworkspace
```

**Swift Package Manager kullanıyorsanız:**
```bash
open kamsrt.xcodeproj
```

### 3. Development Team Ayarlayın

1. Xcode'da projeyi açın
2. Project Navigator'da proje adına tıklayın
3. "Signing & Capabilities" sekmesine gidin
4. "Team" altında kendi Apple Developer hesabınızı seçin
5. Bundle Identifier'ı benzersiz bir değere değiştirin (örn: `com.yourname.kamsrt`)

### 4. OBS Studio'yu Hazırlayın

OBS Studio'da SRT stream almak için:

1. OBS Studio'yu açın
2. "Sources" bölümüne gidin
3. "+" butonuna tıklayın ve "Media Source" seçin
4. "Create new" seçin ve bir isim verin
5. "Local File" yerine "Network Stream" seçin
6. "Input" alanına: `srt://YOUR_IP_ADDRESS:6000` formatında girin
   - Örnek: `srt://192.168.1.100:6000`
7. "OK" butonuna tıklayın

**Alternatif Yöntem (OBS 28+):**

1. OBS Studio'yu açın
2. "Settings" > "Stream" bölümüne gidin
3. "Service" olarak "Custom..." seçin
4. "Server" alanına: `srt://YOUR_IP_ADDRESS:6000` formatında girin

**Not:** OBS Studio'nun SRT desteği için OBS 28 veya üzeri versiyon gerekir.

### 5. Uygulamayı Çalıştırın

1. iPhone/iPad'inizi Mac'inize bağlayın
2. Xcode'da cihazınızı seçin
3. ▶️ (Play) butonuna tıklayın veya `Cmd+R` tuşlarına basın
4. İlk çalıştırmada kamera izni isteyecektir - "Allow" seçin

## Kullanım

1. Uygulamayı açın
2. OBS'inizin çalıştığı bilgisayarın IP adresini girin (örn: `192.168.1.100`)
3. Port numarasını girin (varsayılan: `6000`)
4. ▶️ (Play) butonuna tıklayarak streaming'i başlatın
5. 🔄 (Rotate) butonu ile ön/arka kamera arasında geçiş yapın
6. ⏹️ (Stop) butonu ile streaming'i durdurun

## HaishinKit Kullanımı

Bu proje **HaishinKit.swift** kütüphanesini kullanarak SRT streaming yapıyor. HaishinKit:

- ✅ iOS için optimize edilmiş streaming kütüphanesi
- ✅ SRT, RTMP, HLS gibi protokolleri destekler
- ✅ Otomatik video/audio encoding
- ✅ Düşük gecikme (low latency)
- ✅ Swift ile yazılmış, kolay entegrasyon

### HaishinKit Dokümantasyonu

Daha fazla bilgi için: https://github.com/shogo4405/HaishinKit.swift

## Proje Yapısı

```
kamsrt/
├── AppDelegate.swift          # Uygulama delegate
├── SceneDelegate.swift        # Scene yönetimi
├── ContentView.swift          # Ana UI (SwiftUI)
├── CameraManager.swift        # Kamera yakalama yönetimi (AVFoundation)
├── VideoEncoder.swift         # H.264 video encoding (artık kullanılmıyor, HaishinKit kullanılıyor)
├── SRTStreamer.swift         # SRT streaming (HaishinKit ile)
├── Info.plist                # Uygulama ayarları ve izinler
└── Assets.xcassets/          # Görseller ve ikonlar
```

## Teknik Detaylar

- **Kamera Yakalama:** AVFoundation framework kullanılarak gerçekleştirilir
- **Video Encoding:** HaishinKit otomatik olarak H.264 encoding yapar
- **Streaming:** HaishinKit'in SRTStreamConnection sınıfı ile gerçek SRT protokolü kullanılır
- **UI:** SwiftUI ile modern, responsive arayüz

## Bilinen Sınırlamalar

1. **Simulator:** iOS Simulator'da kamera çalışmaz, gerçek cihaz gerekir.
2. **Network:** OBS ve iPhone aynı ağda olmalıdır (veya port forwarding yapılmalıdır).
3. **OBS Versiyonu:** OBS Studio 28 veya üzeri versiyon SRT desteği için gereklidir.

## Sorun Giderme

### HaishinKit Import Hatası

Eğer `import HaishinKit` hatası alıyorsanız:

1. CocoaPods kullanıyorsanız: `pod install` komutunu çalıştırın ve `.xcworkspace` dosyasını açın
2. Swift Package Manager kullanıyorsanız: Xcode'da File > Packages > Reset Package Caches

### SRT Bağlantı Hatası

1. OBS'inizin çalıştığı bilgisayarın IP adresinin doğru olduğundan emin olun
2. Port'un açık olduğundan emin olun (firewall kontrolü)
3. OBS'de Media Source'un doğru şekilde yapılandırıldığından emin olun

### Kamera İzni Hatası

1. Settings > Privacy > Camera bölümünden uygulamaya izin verin
2. Uygulamayı yeniden başlatın

## Geliştirme

### HaishinKit Ayarlarını Özelleştirme

`SRTStreamer.swift` dosyasında stream ayarlarını değiştirebilirsiniz:

```swift
// Video ayarları
stream?.videoSettings.videoSize = .init(width: 1920, height: 1080)
stream?.videoSettings.bitrate = 5_000_000 // 5 Mbps
stream?.videoSettings.profileLevel = kVTProfileLevel_H264_Baseline_AutoLevel

// Audio ayarları
stream?.audioSettings.bitrate = 128_000
```

## Lisans

Bu proje açık kaynaklıdır ve özgürce kullanılabilir.

HaishinKit kütüphanesi BSD-3-Clause lisansı altında lisanslanmıştır.

## Katkıda Bulunma

Pull request'ler memnuniyetle karşılanır. Büyük değişiklikler için önce bir issue açarak neyi değiştirmek istediğinizi tartışın.

## Destek

Sorunlar için GitHub Issues kullanın.

## Referanslar

- [HaishinKit.swift GitHub](https://github.com/shogo4405/HaishinKit.swift)
- [OBS Studio SRT Guide](https://obsproject.com/wiki/Streaming-With-SRT)
- [SRT Protocol](https://www.srtalliance.org/)
