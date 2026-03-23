# İmanPower — Flutter + Supabase Uygulama Geliştirme Promptu

Aşağıdaki promptu bir AI coding assistant'a vererek uygulamanın ilk versiyonunu ürettir.

---

## PROMPT

Sen kıdemli bir **Flutter mobile architect + product designer + full-stack engineer** olarak çalışıyorsun. Bana **İmanPower** adında, İslam dinine inanan kullanıcılar için geliştirilecek, piyasadaki klasik dini uygulamalardan daha **modern, premium, sakin, estetik ve davranış tasarımı odaklı** bir mobil uygulama üret.

Bu uygulama sıradan bir “namaz vakti + tesbih + kıble” uygulaması gibi görünmemeli. Hedefimiz, kullanıcının günlük manevi akışını yöneten, görsel olarak çok güçlü, premium hissiyat veren, güvenilir, hızlı ve doğru çalışan bir ürün çıkarmak.

Uygulama **Flutter** ile geliştirilecek. Veritabanı ve auth için **Supabase** kullanılacak. Gerekli yerlerde **Supabase Edge Functions** veya uygun backend servisleri kullanılabilir. Mimari gerçekten üretime uygun olsun. Kod dağınık, deneme amaçlı veya oyuncak seviyesinde olmasın.

Kod üretirken hem **Android** hem **iOS** düşün. Null safety, temiz mimari, sürdürülebilir klasör yapısı, test edilebilirlik ve performans odaklı ilerle.

---

# 1) Ürün Vizyonu

İmanPower'ın temel farkı şu olsun:

- Uygulama yalnızca bilgi gösteren bir dini araç değil, **“günlük manevi yön paneli”** gibi çalışsın.
- Kullanıcı uygulamayı açtığında sadece namaz vakitleri değil, o ana uygun bir deneyim görsün:
  - şu anki vakit durumu
  - bir sonraki vakte kalan süre
  - kısa ve sakin bir “odak kartı”
  - o güne özel mikro hedefler
  - minimal ama etkileyici ilerleme hissi
- Tasarım dili gösterişli ama abartılı değil; **premium, sade, derinlikli ve huzur veren** bir karaktere sahip olsun.
- Uygulama, suçluluk hissi oluşturan agresif dini dil kullanmasın; daha çok **nazik rehberlik**, **istikrar**, **niyet**, **günlük ritim** yaklaşımı kullansın.
- Kullanıcıya “görev listesi” değil, **manevi akış deneyimi** sunsun.

---

# 2) Ana Özellikler

## 2.1 Onboarding

Şık ve kısa onboarding tasarla:

- Uygulamanın amacı
- Konum izni isteme mantığı
- Bildirim izni isteme mantığı
- Mezhep / hesaplama yöntemi / ezan tercihi / dil / tema seçimi
- Kullanıcıya çok soru sormadan premium bir başlangıç deneyimi ver

Onboarding sonunda:
- anonymous veya email / magic link / Google / Apple ile giriş seçenekleri sun
- guest mode desteklenebilir ama kullanıcı verileri senkronizasyon için giriş teşvik edilsin

---

## 2.2 Ana Sayfa — “Spiritual Dashboard”

Ana ekran bu uygulamanın en ayırt edici ekranı olsun.

Ana ekran bileşenleri:

1. **Hero Prayer Card**
   - Bulunulan şehir / konum
   - Hicri ve Miladi tarih
   - İçinde bulunulan namaz vakti
   - Bir sonraki vakte geri sayım
   - Güneş doğumu bilgisi
   - Dinamik gradient / blur / glow etkileri
   - Hafif, premium animasyonlar

2. **Today Flow Section**
   - “Bugünkü manevi akış” kartları
   - Örn: “Sabah için kısa niyet”, “Öğle arası 2 dakikalık tefekkür”, “Yatsı sonrası kısa zikir önerisi”
   - Bunlar yargılayıcı değil, motive edici dille yazılsın

3. **Consistency / Rhythm Widget**
   - Sert gamification yerine yumuşak ilerleme dili
   - “istikrar”, “ritim”, “denge” temalı gösterimler
   - Kullanıcı isterse streak görebilsin ama uygulama ana tonunu bozmasın

4. **Quick Actions**
   - Namaz vakitleri
   - Kıble bulucu
   - Zikir / dhikr sayacı
   - Günlük dua / ayet / hadis kartı
   - Notlar / reflection

5. **Mood / Reflection Card**
   - Kullanıcı kısa not alabilsin: “Bugün nasıl hissediyorsun?”
   - Çok güçlü journaling şart değil ama hafif ve zarif bir deneyim olsun

---

## 2.3 Namaz Vakitleri

Bu alan çok doğru çalışmalı.

Gereksinimler:

- Kullanıcının konumunu doğru al
- Konum izni yoksa şehir seçimi ile manuel fallback sun
- Namaz vakitlerini güvenilir hesaplama yöntemi ile hesapla
- Farklı calculation method seçenekleri sun
- Asr için farklı juristic method desteği olsun
- Yüksek enlem bölgeleri için fallback mantığı düşün
- Kullanıcının timezone bilgisini doğru yönet
- DST / timezone kaynaklı hatalara dikkat et
- Günlük ve haftalık görünüm sun
- Bir sonraki vakte kalan süreyi saniye hassasiyetinde güncelle
- Vakit geçmişse UI otomatik yeni vakte geçsin
- Cihaz offline olduğunda son bilinen güvenilir veriyi göster
- Konum değişince vakitler yeniden hesaplansın

Namaz vakitleri ekranında:
- çok temiz tipografi
- aktif vakit vurgusu
- soft animations
- kart tabanlı düzen
- sabah, güneş, öğle, ikindi, akşam, yatsı net biçimde listelensin

Teknik not:
- Prayer time hesaplamasını cihazda güvenilir bir kütüphane ile yap
- Supabase'e yalnızca user preferences, saved city, calculation settings, reminder settings ve history gibi veriler yaz
- Temel vakit hesaplaması internet bağımlı olmasın

---

## 2.4 Kıble Bulucu

- Compass tabanlı kıble ekranı yap
- Sensör verisi destekleniyorsa kullan
- Desteklenmeyen cihazlarda açıklayıcı fallback göster
- Kullanıcıya kalibrasyon rehberi sun
- Çok şık ve minimal bir kıble ekranı tasarla
- Hafif parallax / radial glow / needle animation kullanılabilir
- Kullanıcı deneyimi meditatif hissettirsin

---

## 2.5 Zikir / Dhikr Modülü

- Minimal dijital sayaç
- Haptic feedback opsiyonu
- Farklı zikir preset’leri
- Kullanıcı kendi preset’ini oluşturabilsin
- Günlük toplam / geçmiş / favoriler tutulabilsin
- Tasarım premium ve sade olsun; çocukça görünmesin

---

## 2.6 Dua / Ayet / Hadis / Günlük İlham Kartları

- Her gün gösterilebilecek içerik kartları üret
- Bunlar Supabase veritabanından gelebilir
- Admin paneli yoksa bile seed data mantığı kur
- İçerikler kategorize edilsin
- Favorilere ekleme olsun
- Kart geçiş animasyonları kaliteli olsun
- Türkçe odaklı başla ama çoklu dil mimarisi hazır olsun

---

## 2.7 Kısa Reflection / Journal

- Kullanıcı günlük kısa not bırakabilsin
- Bugünün notu, duygu etiketi, niyet gibi hafif alanlar olsun
- Güzel bir timeline veya card history görünümü tasarla
- Arama şart değil ama düzenli ve sakin görünmeli

---

## 2.8 Bildirim Sistemi

- Namaz vakti bildirimleri
- Kullanıcıya özel aç/kapat ayarları
- Her vakit için ayrı reminder tercihi
- Sessiz hatırlatma / normal bildirim / ezan sesi seçenekleri
- Yerel notification altyapısı kullan
- Saat değişimi veya timezone değişiminde notification’ları tekrar schedule et
- Uygulama yeniden açıldığında senkron doğrulama yap

---

# 3) Diğer Uygulamalardan Farklılaştıran Tasarım Yaklaşımı

Uygulama şu tasarım ilkelerine sahip olsun:

- **Dark luxury + spiritual calm** estetiği
- Koyu arka planlar üzerinde yumuşak gradientler
- Cam efekti / blur / translucent surface’ler kontrollü kullanılsın
- Altın, zümrüt, lacivert, füme gibi premium renk paleti seçenekleri
- Büyük ve temiz tipografi
- Bol boşluk, nefes alan layout
- Abartısız ama çok kaliteli mikro animasyonlar
- Ekran geçişlerinde yumuşak motion design
- Skeleton loading, shimmer, fade, slide, scale animasyonları
- Hedef: App Store’da görünce üst segment bir wellness + faith ürünü gibi hissettirsin

Animasyon prensipleri:
- 60fps hedefle
- Aşırı hareketten kaçın
- Her animasyon işlevsel olsun
- Prayer card state değişimlerinde animasyon kullan
- Tab geçişleri zarif olsun
- Countdown, glow, blur, breathing light gibi sakin efektler tercih et

---

# 4) Teknik Mimari

Aşağıdaki teknik prensiplerle ilerle:

## 4.1 Flutter Architecture

Tercih edilen yapı:
- **Feature-first folder structure**
- **Clean architecture** yaklaşımı
- State management için **Riverpod** (tercihen flutter_riverpod)
- Routing için **go_router**
- Immutable modeller
- JSON serialization
- Repository pattern
- Use case katmanı
- Error handling standardize edilmiş olsun
- Logging ve analytics altyapısına hazır olsun

Örnek klasör yapısı:

```text
lib/
  app/
    app.dart
    router/
    theme/
    core/
  features/
    auth/
    onboarding/
    dashboard/
    prayer_times/
    qibla/
    dhikr/
    reflections/
    content/
    notifications/
    settings/
  shared/
    widgets/
    services/
    utils/
```

---

## 4.2 Supabase Kullanımı

Supabase’i şu amaçlarla kullan:

- Auth
- User profile
- User preferences
- Saved settings
- Reflection notes
- Favorites
- Content cards
- Dhikr presets
- Optional streak / consistency summaries
- Remote config benzeri bazı içerikler

Ama kritik not:
- **Prayer time calculation core logic cihazda çalışsın**
- İnternet yokken temel işlevler bozulmasın
- Supabase yalnızca senkronizasyon ve kullanıcı verileri için ana kaynak olsun

Gerekirse şunları kullan:
- Supabase Auth
- Postgres
- Row Level Security
- Storage
- Edge Functions
- Realtime sadece gerçekten gerekiyorsa

---

## 4.3 Backend / Server Logic

Backend gerekiyorsa minimum ama sağlam kur:

Kullanılabilecek alanlar:
- içerik besleme
- günlük içerik rotasyonu
- push orchestration gerekiyorsa yardımcı servisler
- admin/seed işlemleri
- analytics events pipeline

Ancak namaz vakti hesaplamasını sunucuya bağımlı hale getirme.

---

# 5) Doğruluk ve Güvenilirlik Şartları

Bu bölüm çok önemli. Kod üretirken bunları gerçekten uygula:

## 5.1 Konum

- Konum izni akışını düzgün tasarla
- denied, denied forever, restricted gibi durumları ele al
- Son bilinen konum ve güncel konumu yönet
- Konum alamazsa kullanıcıyı boş ekranda bırakma
- Manuel şehir seçme ekranı sun
- Şehir seçimi ile enlem/boylam eşlemesi yap
- Konum hassasiyetini gereksiz aşırı isteme
- Batarya dostu yaklaşım kullan

## 5.2 Namaz Vakti Hesabı

- Güvenilir prayer calculation package kullan
- Calculation method ayarlanabilir olsun
- Madhab seçimi olsun
- Timezone doğru hesaplanmalı
- Gün değişiminde otomatik yenilenmeli
- Vakitler doğru sırada ve doğru locale formatında gösterilmeli
- Offline durumda fallback doğru çalışmalı

## 5.3 Notification Güvenilirliği

- Uygulama açıldığında schedule ile gerçek vakitleri kıyasla
- Saat dilimi değişirse yeniden kur
- Yaz saati değişimlerini dikkate al
- Kullanıcı ayarlarını persist et

---

# 6) Veri Modeli Tasarımı

Supabase için örnek tablo yapıları tasarla ve SQL migration üret:

- profiles
- user_preferences
- prayer_settings
- reflections
- dhikr_presets
- dhikr_sessions
- content_cards
- user_favorites
- notification_preferences
- consistency_snapshots

Her tabloda:
- id
- created_at
- updated_at
- user relation gerekiyorsa auth.uid ile ilişkili yapı
- RLS policy’ler
- indexler
- gerekli unique constraint’ler

İstediğim çıktı içinde:
- Supabase SQL migration dosyaları
- örnek RLS policy’leri
- seed data stratejisi

---

# 7) Paket / Kütüphane Seçimi

Uygun, güncel ve stabil paketler seç.

Tercih edilen örnek alanlar:
- state management
- routing
- supabase flutter client
- local notifications
- geolocation
- permissions
- compass / sensors
- prayer time calculation
- intl / localization
- animations
- secure storage
- offline cache

Her paket seçimini kısa gerekçeyle açıkla.

Namaz vakti ve konum için güvenilir kütüphane seçimi yap. Mümkünse şu yaklaşımı değerlendir:
- konum için güvenilir Flutter geolocation paketi
- prayer calculation için cihaz içinde çalışan güvenilir Dart paketi

---

# 8) UI / UX Beklentileri

Aşağıdaki ekranları tasarla ve kodla:

1. Splash
2. Onboarding
3. Auth
4. Home Dashboard
5. Prayer Times Detail
6. Qibla Finder
7. Dhikr Counter
8. Reflection Journal
9. Daily Content
10. Settings
11. Location / Calculation Preferences
12. Notification Preferences

Her ekran için:
- modern layout
- responsive davranış
- reusable widget sistemi
- loading, empty, error, success state’leri
- erişilebilirlik
- dark mode first ama light mode da desteklenebilir

UI component sistemi kur:
- app cards
- gradient containers
- glass panels
- section headers
- animated progress rings
- time chips
- icon buttons
- bottom navigation / floating nav

---

# 9) Tasarım Tonu

Metin dili şu özellikte olsun:
- sakin
- saygılı
- modern
- motive edici
- gösterişsiz
- yargılayıcı olmayan
- premium wellness uygulaması tonu ile uyumlu

Örnek ton:
- “Bir sonraki vakte kalan süre”
- “Bugün niyetini tazele”
- “Kısa bir duraklama, derin bir nefes”
- “Ritmini koruyorsun”

Aşırı vaaz veren, kullanıcıyı suçlayan, sert hatırlatmalar kullanma.

---

# 10) Performans ve Kalite

Şunları uygula:

- widget rebuild optimizasyonu
- gereksiz network çağrısından kaçınma
- caching
- offline-first düşünce
- graceful degradation
- hata loglama altyapısı
- unit test
- widget test
- kritik use-case testleri

Özellikle test yaz:
- prayer calculation wrapper
- location permission flow
- settings persistence
- notification scheduling logic
- reflection CRUD

---

# 11) Güvenlik

- Supabase anon key kullanımını doğru yönet
- secret bilgileri istemciye gömme hatası yapma
- Edge Functions secret yönetimi düzgün olsun
- RLS açık ve anlamlı olsun
- Kullanıcı sadece kendi verisini okuyup yazabilsin
- Input validation yap

---

# 12) Çıktı Formatı

Bana çıktıyı parça parça ama derli toplu şekilde ver.

Sıra şu şekilde olsun:

1. Ürün özeti
2. Farklılaştırıcı özellikler
3. Teknik mimari özeti
4. Paket önerileri ve nedenleri
5. Supabase şema ve migration’lar
6. Flutter klasör yapısı
7. Ana ekran ve diğer ekranların widget mimarisi
8. Tema sistemi
9. Örnek kritik ekran kodları
10. Servisler (location, prayer calculation, notification, supabase)
11. State management yapısı
12. Test örnekleri
13. Uygulamayı ayağa kaldırma adımları
14. Geliştirme roadmap’i

Önemli:
- Sadece fikir verme; **gerçek kod üret**
- Placeholder mantığında bırakma
- Çalıştırılabilir iskelet oluştur
- Gerekli yerlerde ayrıntılı açıklama ekle
- Kod bloklarını dosya adı belirterek ver
- Üretim kalitesine yakın bir başlangıç ver

---

# 13) Özellikle İstediğim Farklılaştırıcı Dokunuşlar

Bunları uygulamaya mutlaka düşünerek entegre et:

## A. Spiritual Flow Engine
Kullanıcının gün içindeki vakte göre ana ekrandaki içerik, ton ve görsel atmosfer hafifçe değişsin.
Örnek:
- Sabah: daha serin tonlar, tazelik hissi
- Akşam: daha sıcak ve derin tonlar
- Gece: daha sakin, koyu, huzurlu görünüm

## B. Ambient Motion UI
- Prayer card üzerinde hafif nefes alan ışık
- Countdown sırasında çok hafif hareket
- Qibla ekranında derinlik hissi
- Kart girişlerinde premium motion

## C. Soft Consistency Design
- Kullanıcıyı oyunlaştırma ile yormadan devamlılık hissi ver
- “7 gün üst üste” gibi kaba vurgu yerine daha zarif sunum yap

## D. Reflection + Faith Blend
- Uygulama yalnızca ritüel takibi değil, kısa iç gözlem alanı da sunsun
- Bu sayede ürün daha özgün olsun

---

# 14) Kod Kalitesi İçin Katı Kurallar

- Tüm kod null-safe olsun
- Linter uyumlu olsun
- Gereksiz büyük widget’ları böl
- Magic number ve magic string azalt
- Tema değerlerini merkezileştir
- Hardcoded text yerine localization’a hazır yapı kur
- Async hata yönetimi yap
- Loading state’leri atlama
- Permission akışlarını yarım bırakma
- iOS ve Android platform izin açıklamalarını unutma

---

# 15) Özel Teknik Beklentiler

Aşağıdaki teknik detayları özellikle uygula:

- Konum için güvenilir Flutter geolocation çözümü kullan
- Prayer time için cihaz tarafında çalışan güvenilir Dart çözümü kullan
- Supabase auth + profile + preferences uçtan uca hazır olsun
- Local notification scheduling timezone-aware olsun
- App ilk açılışta demo verilerle boş görünmesin
- Home dashboard state’i hızlı açılsın
- Tasarım sistemi token tabanlı olsun
- Theme extension kullan
- Gerekirse custom painter / implicit animations kullan

---

# 16) Benden Beklenen Nihai Sonuç

Bu promptu uyguladığında bana:

- farklı hissettiren bir ürün yaklaşımı,
- güçlü bir Flutter mimarisi,
- Supabase tarafı düşünülmüş veri modeli,
- doğru konum ve doğru namaz vakti mantığı,
- modern ve animasyonlu UI,
- üretime yakın başlangıç kod tabanı

sun.

Eksik, yüzeysel, “sonra yapılır” türü bırakılmış bir sonuç istemiyorum. En azından sağlam bir **v1 production-grade foundation** ver.

---

## Teknik referans notu

Bu promptta şu yaklaşımı temel al:

- Flutter tarafında konum için **geolocator** benzeri güvenilir bir paket tercih et; bu paket Flutter için çapraz platform konum API’leri sağlar. citeturn647650search0
- Prayer time hesaplama için cihaz içinde çalışan, Dart uyumlu bir kütüphane tercih et; **adhan_dart** bu amaçla yüksek hassasiyetli namaz vakti hesaplaması sunduğunu belirtir. citeturn647650search1turn647650search10
- Backend, auth ve veri katmanı için Flutter ile **Supabase** entegrasyonunu resmi Flutter quickstart yaklaşımına göre kurgula. citeturn647650search2turn647650search11

---

## Bonus İstek

Mümkünse sonunda ayrıca şunları da üret:

1. kısa ürün adı açıklaması
2. app store açıklama taslağı
3. premium renk paleti önerileri
4. font eşleşme önerileri
5. gelecekte eklenecek v2 özellikleri

