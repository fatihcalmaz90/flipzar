# Flipzar: App Store'a yayın rehberi

Oyunun kendisi (`assets/index.html`) Android ve iOS'ta aynı dosya. iOS uygulaması onu yerel bir kabukla çalıştırıyor:

| | Android | iOS |
|---|---|---|
| Kabuk | `src/.../MainActivity.java` | `ios/Flipzar/GameViewController.swift` |
| Titreşim | Vibrator (medya titreşimi) | Taptic Engine (`UIImpactFeedbackGenerator`) |
| Sallama | İvmeölçer, eşik 2.3 g | İvmeölçer (CoreMotion), eşik 2.3 g |
| Ekran açık kalır | `FLAG_KEEP_SCREEN_ON` | `isIdleTimerDisabled` |
| Derleme | `build.ps1` (bu bilgisayarda) | Mac veya GitHub Actions |

Oyunda bir değişiklik yapınca iki platform da onu alır.

---

## 1. Hesaplar (senin yapman gerekenler)

1. **Apple Developer Program:** developer.apple.com/programs adresinden üye ol. Yıllık 99 USD; bireysel hesap için Apple ID ve kimlik doğrulaması yeterli. Onay genelde 1–2 gün sürer.
2. **App Store Connect'te uygulama kaydı:** appstoreconnect.apple.com → Apps → "+" → New App
   - Platform: iOS
   - Name: **Flipzar** (alınmışsa "Flipzar: Dice & Coin" gibi bir varyasyon dene)
   - Primary language: English
   - Bundle ID: **com.flipzar.app**. Önce developer.apple.com → Identifiers bölümünde oluştur. Bu kimlik başkası tarafından alınmışsa `ios/project.yml` içindeki `PRODUCT_BUNDLE_IDENTIFIER` değerini de değiştir.
   - SKU: `flipzar-ios`

## 2. Derleme: iki yol

### A) Mac varsa (en kolay)
```bash
brew install xcodegen
cd ios && xcodegen          # Flipzar.xcodeproj oluşur
open Flipzar.xcodeproj
```
Xcode'da Signing & Capabilities → Team = kendi hesabın. Ardından Product → Archive → Distribute App → App Store Connect.

### B) Mac yoksa: GitHub Actions (bulutta Mac)
1. Bu `flipzar` klasörünü bir GitHub deposuna yükle (`.gitignore` anahtarları ve derleme çıktılarını dışarıda bırakır).
2. Her push'ta `.github/workflows/ios.yml` projeyi simülatör için derler. Bu, kodun derlendiğinin kontrolüdür ve hesap gerektirmez.
3. TestFlight'a yüklemek için App Store Connect → Users and Access → Integrations → **App Store Connect API** bölümünde bir anahtar oluştur (rol: App Manager). Ardından depoya şu gizli değerleri (secrets) ekle:
   - `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` (.p8 dosyasının içeriği)
4. Actions → iOS → **Run workflow**, "upload" kutusu işaretli. Derleme imzalanıp TestFlight'a gider.

## 3. App Store sayfası için gerekenler

> Tüm alanların kopyala-yapıştır cevapları: [store/APP_STORE_CONNECT.md](store/APP_STORE_CONNECT.md)

| Gereken | Durum |
|---|---|
| Uygulama simgesi 1024×1024 | ✅ `ios/Flipzar/Assets.xcassets/AppIcon.appiconset` |
| Gizlilik manifesti | ✅ `PrivacyInfo.xcprivacy` (veri toplanmıyor, izleme yok) |
| Şifreleme beyanı | ✅ `ITSAppUsesNonExemptEncryption = false` |
| Ekran görüntüleri: iPhone 6.9" (1320×2868) | ✅ `store/screenshots/` (5 adet) |
| **Gizlilik politikası URL'si** | ✅ https://fatihcalmaz90.github.io/flipzar/privacy.html |
| Destek URL'si | ✅ https://fatihcalmaz90.github.io/flipzar/support.html |
| App Privacy formu | "Data Not Collected" seç |
| Yaş derecelendirmesi | Tüm sorulara "None" → 4+ (gerçek para veya kumar yok) |
| Kategori | Games → Board (ikincil: Entertainment) |

### Önerilen sayfa metinleri (İngilizce)

**Subtitle (30 karakter):** `Roll dice & flip a coin`

**Keywords (100 karakter):**
`dice,roller,coin,flip,toss,heads,tails,d6,random,decide,board game,tabletop,shake,party,picker`

**Description:**
> Flipzar is the quickest way to roll dice or flip a coin.
>
> Tap the dice or just shake your phone. No buttons, no menus, no waiting.
>
> • Roll 1 to 5 dice, with the total shown big and clear
> • Switch between realistic 3D dice and clean 2D dice
> • Flip a gold coin: Heads or Tails
> • Shake to roll, with satisfying haptic feedback (can be turned off)
> • Big, high-contrast dice that read well on camera and in live streams
> • Roll history with averages and heads/tails counts
> • Light and dark mode
> • Works offline. No account, no tracking, no data collected.
>
> Perfect for board games, party games, quick decisions and streams.

**Promotional text (170):** `Tap or shake to roll up to 5 dice or flip a coin. Big, clear dice made for game night and live streams.`

## 4. İnceleme (review) notları

- Apple'ın **4.2 "Minimum functionality"** kuralı, web sitesini paketleyen uygulamaları reddedebiliyor. Flipzar tamamen çevrimdışı çalışıyor, yerel titreşim ve sallama kullanıyor ve tarayıcı arayüzü göstermiyor. Bu yüzden risk düşük, ama sıfır değil. Reddedilirse genelde yerel bir özellik eklemek yeterli olur (örneğin ses efektleri, ana ekran widget'ı, zar kaplamaları).
- "Notes for reviewer" alanına şunu yaz: *"Tap the dice or shake the device to roll. The vibration icon toggles haptics."*
- Başka oyunların marka adlarını (ör. tescilli zar oyunu isimleri) başlıkta, açıklamada veya anahtar kelimelerde kullanma; Apple bunu marka ihlali sayıp reddedebilir.
