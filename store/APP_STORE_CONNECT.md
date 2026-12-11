# Flipzar: App Store Connect'e kopyala-yapıştır cevapları

Apple Developer üyeliği onaylandıktan sonra App Store Connect'te sırayla bu alanları doldur.
Kalın yazılanlar kutuya aynen yapıştırılacak metinler.

---

## 1. Yeni uygulama (My Apps → + → New App)

| Alan | Değer |
|---|---|
| Platforms | iOS |
| Name | **Flipzar** (alınmışsa: **Flipzar: Dice & Coin Flip**) |
| Primary Language | English (U.S.) |
| Bundle ID | **com.flipzar.app** (önce developer.apple.com → Identifiers'ta oluştur) |
| SKU | **flipzar-ios-001** |
| User Access | Full Access |

> Bundle ID değişirse `ios/project.yml` içindeki `PRODUCT_BUNDLE_IDENTIFIER` da aynı yapılmalı. Haber ver, ben değiştiririm.

## 2. App Information

| Alan | Değer |
|---|---|
| Subtitle (30) | **Roll dice & flip a coin** |
| Category, Primary | **Games** → Subcategory **Board** |
| Category, Secondary | **Entertainment** |
| Content Rights | "Does not contain, show, or access third-party content" |
| Age Rating | Anketteki her soruya **None / No** → sonuç **4+** |
| Privacy Policy URL | **https://fatihcalmaz90.github.io/flipzar/privacy.html** |

**Age Rating anketinde dikkat:** "Simulated Gambling" = **None**. Zar ve yazı tura kumar değildir; para, puan veya ödül yok.

## 3. App Privacy (Data Collection)

- "Do you or your third-party partners collect data from this app?" → **No, we do not collect data from this app**
- Sonuç etiketi: **Data Not Collected**

Uygulamanın içindeki `PrivacyInfo.xcprivacy` dosyası da bununla uyumlu.

## 4. Pricing and Availability

| Alan | Değer |
|---|---|
| Price | **Free (0)** |
| Availability | All countries (AB için aşağıdaki Trader kararına bak) |

## 5. AB Digital Services Act: Trader Status (Business → Compliance)

- Uygulamadan **para kazanmıyorsan** (reklam yok, satın alma yok): **"I'm not a trader"**. İletişim bilgilerin mağazada gösterilmez.
- **"I'm a trader"** dersen adresin, telefonun ve e-postan AB mağazalarında **herkese açık** yayınlanır.
- Bu kararı sen vermelisin; emin değilsen tacir olmadığını beyan etmek ya da AB'yi dağıtımdan çıkarmak mümkün.

## 6. Version 1.2 (iOS App → 1.2 Prepare for Submission)

**Promotional Text (170)**
```
Tap or shake to roll up to five big dice or flip a coin. Clean, fast and made for game night.
```

**Description**
```
Flipzar is the simplest way to roll dice and flip a coin.

TAP OR SHAKE
No buttons to hunt for. Tap the dice or just shake your phone.

BIG, CLEAR DICE
Roll 1 to 5 dice, sized to fill the screen so everyone at the table can see the result. Switch between realistic 3D dice and clean 2D dice at any time.

HEADS OR TAILS
Flip a coin for quick decisions, with a satisfying toss animation.

HISTORY AND STATS
See your last rolls and flips, with totals, average and highest roll.

THOUGHTFUL DETAILS
• Haptic feedback you can switch off
• Light and dark mode
• Screen stays awake while you play
• Fair results from a secure random generator
• Works offline

PRIVATE BY DESIGN
No account, no ads, no tracking. Your history stays on your device.
```

**Keywords (100)**
```
dice,roller,coin,flip,toss,heads,tails,d6,random,decide,board game,tabletop,shake,party
```

| Alan | Değer |
|---|---|
| Support URL | **https://fatihcalmaz90.github.io/flipzar/support.html** |
| Marketing URL | **https://fatihcalmaz90.github.io/flipzar/** (isteğe bağlı) |
| Copyright | **2026 Adın Soyadın** (Apple geliştirici hesabındaki ad ile aynı olmalı) |
| Version | 1.2 |

**Screenshots → iPhone 6.9" Display** (sırayla sürükle-bırak, `store/screenshots/` klasöründen):
1. `1-dice-3d.png`
2. `2-five-dice.png`
3. `3-coin.png`
4. `4-history.png`
5. `5-dark.png`

Hepsi 1320×2868 PNG. Daha küçük iPhone boyutları için Apple bunları otomatik ölçekler. iPad gerekmez çünkü uygulama sadece iPhone için.

**Build:** TestFlight'a yüklenen derlemeyi seç (GitHub Actions → iOS → Run workflow → upload: true).

## 7. App Review Information

| Alan | Değer |
|---|---|
| Sign-in required | **No** |
| Contact | Adın, telefonun, e-postan (sadece Apple görür, yayınlanmaz) |

**Notes**
```
Flipzar needs no account and works offline.
- Tap the dice (or the coin in the Coin tab) to roll/flip.
- Shake the device to roll; this uses the accelerometer via Core Motion while the app is open. No motion data is stored.
- The phone icon (top right) toggles haptic feedback; the clock icon opens the roll history.
- Use - / + to choose 1 to 5 dice and 2D / 3D to switch styles.
The app collects no data and contains no ads, purchases or gambling.
```

## 8. Gönderim

- Version Release: **Manually release this version** (onaydan sonra yayın tarihini sen seçersin)
- **Add for Review → Submit**. İnceleme genelde 24–48 saat sürer.

---

### Kontrol listesi

- [x] Gizlilik politikası sayfası: https://fatihcalmaz90.github.io/flipzar/privacy.html
- [x] Destek sayfası: https://fatihcalmaz90.github.io/flipzar/support.html
- [x] 5 ekran görüntüsü, 1320×2868
- [x] Uygulama simgesi 1024×1024, açıklama, anahtar kelimeler, inceleme notu
- [x] iOS projesi bulutta derleniyor
- [ ] Apple Developer Program üyeliği (99 USD/yıl)
- [ ] Bundle ID ve App Store Connect kaydı
- [ ] API anahtarı ve 4 GitHub secret → TestFlight derlemesi (adımlar: `APP_STORE.md`)
- [ ] TestFlight'ta gerçek iPhone'da deneme
- [ ] Trader beyanı
