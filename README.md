# Hadi Öğrenelim!

Çocuklar için sesli İngilizce öğrenme uygulaması. Hayvanları, renkleri, sayıları ve
alfabeyi dokunarak dinlerler; **Dinle ve Bul** oyunuyla öğrendiklerini sınarlar.

<p align="center">
  <img src="docs/screenshots/home.jpg" width="200" alt="Ana sayfa">
  <img src="docs/screenshots/animals.jpg" width="200" alt="Hayvanlar">
  <img src="docs/screenshots/colors.jpg" width="200" alt="Renkler">
  <img src="docs/screenshots/quiz.jpg" width="200" alt="Dinle ve Bul oyunu">
</p>

## Özellikler

- **Dört kategori:** Hayvanlar (10), Renkler (10), Sayılar (1–10), Alfabe (A–Z).
  Her kartta İngilizce kelime ve Türkçe karşılığı var; dokununca sesi çalar.
- **Dinle ve Bul:** Bir kelime okunur, çocuk dört karttan doğrusunu seçer.
  Her kategoride 10 soru var. İlk denemede bilinen her soru bir yıldız kazandırır.
  Yanlış kart sallanır, doğru kart yeşil olur ve adı görünür.
- **Kart Kart:** Kartlar büyük boy ve tek tek kaydırılır, her kartta ses çalar.
  Karta dokununca ters dönüp İngilizcesini ve Türkçesini gösterir.
  Otomatik oynatma ve son kartta konfeti var.
- **Rekorlar:** Her kategorinin en iyi yıldız sayısı cihazda saklanır ve ana
  sayfadaki kartta görünür. Yeni rekorda kutlama yapılır.
- **Bol animasyon:** Harf harf zıplayan açılış yazısı, yükselen baloncuklar,
  sırayla beliren kartlar, süzülen kapak resimleri, dalgalanan başlıklar,
  dokununca yayılan ses halkaları, doğru cevapta konfeti ve tezahürat,
  art arda doğrularda seri, sonuçta tek tek dolan yıldızlar.
  Cihazda "hareketi azalt" açıksa süs animasyonları durur.
- **Sessiz mod:** Ana sayfadaki hoparlör düğmesiyle bütün sesler kapatılabilir.
- iOS, Android ve web hedefleri var; tablet ve geniş ekranlarda kartlar ortalanır.

## Çalıştırma

[Flutter](https://docs.flutter.dev/get-started/install) 3.50 veya üstü gerekir.

```bash
flutter pub get
flutter run            # bağlı cihaz ya da simülatör
flutter run -d chrome  # web
```

Testler ve kod denetimi:

```bash
flutter analyze
flutter test
```

## Proje yapısı

```
lib/
  main.dart                  Giriş noktası
  app.dart                   MaterialApp ve ses servisinin kurulumu
  core/
    sound.dart               Tek bir yerden ses çalma (just_audio)
    progress.dart            En iyi skorlar (shared_preferences)
    theme.dart               Renkler ve tema
  data/
    models.dart              LearningItem, LearningCategory
    catalog.dart             Bütün içerik (kelimeler, ses ve resim yolları)
  features/
    splash/                  Açılış ekranı
    home/                    Ana sayfa ve kategori kartları
    category/                Bir kategorinin kartları (dört kategori için tek ekran)
    quiz/                    Dinle ve Bul oyunu (kurallar quiz_engine.dart'ta)
    flashcards/              Kart Kart modu
  widgets/                   Ortak kart ve başlık bileşenleri
    anim/                    Konfeti, baloncuk, giriş ve süzülme animasyonları
test/                        Birim ve widget testleri
assets/
  audio/{alphabet,animals,colors,numbers,sfx,intro}/
  images/animals/
```

## Yeni içerik eklemek

1. Ses dosyasını (ve hayvansa resmini) `assets/` altındaki ilgili klasöre koyun.
2. `lib/data/catalog.dart` içindeki listeye bir satır ekleyin.
3. `flutter test` çalıştırın. `catalog_test.dart`, her dosyanın uygulamaya
   gerçekten paketlendiğini kontrol eder.

## Sürüm 2.0'da neler değişti

- **Hata düzeltmesi:** Eski kod `assets/images/animals/`, `assets/audio/color/` ve
  `assets/audio/numeric_en/` gibi diskte olmayan klasörlere işaret ediyordu.
  Bu yüzden hayvan resimleri ile hayvan, renk ve sayı sesleri hiç yüklenmiyordu.
- Dört kopya ekran tek bir `CategoryScreen` ekranında birleşti. İçerik tek dosyada toplandı.
- Her kartın kendi `AudioPlayer`'ını açması yerine uygulama genelinde iki oynatıcı
  kullanılıyor. Hızlı dokunuşlarda sesler üst üste binmiyor.
- `runApp` iki kez çağrılıyordu, açılış ekranında `mounted` kontrolü olmayan
  zamanlayıcılar vardı; düzeltildi.
- Flutter 3.50 / Dart 3.14, Material 3 ve `material_ui` paketi, `flutter_lints` 6.
- Android, iOS ve web klasörleri güncel şablonla yeniden oluşturuldu
  (Gradle Kotlin DSL; uygulama kimliği `com.hdsubsidium.hadi_ogrenelim`).
- Türkçe karakterli dosya adları (`sayılar`) ASCII yapıldı. Kullanılmayan JSON
  dosyaları, Bengalce yazı tipleri ve ağdan font indiren `google_fonts` kaldırıldı.
- Cabin Sketch yazı tipinde ğ, ş ve İ harfleri yok; "Öğrenelim" gibi başlıklar iki
  farklı yazı tipiyle çiziliyordu. Türkçe arayüz artık Baloo 2 ile yazılıyor,
  Cabin Sketch yalnızca İngilizce öğrenme içeriğinde (harf, rakam, kelime) kullanılıyor.
- Testler (24 adet) ve GitHub Actions CI eklendi.

## Lisans ve kaynaklar

Yazı tipleri SIL Open Font License ile dağıtılır:
[Baloo 2](https://fonts.google.com/specimen/Baloo+2) (Latin alt kümesi, `assets/fonts/OFL-Baloo2.txt`) ve
[Cabin Sketch](https://fonts.google.com/specimen/Cabin+Sketch).
