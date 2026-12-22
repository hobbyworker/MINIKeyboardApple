<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Uygulama simgesi"></p>

<h1 align="center">Mac için makro klavye yapılandırma aracı</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://mini-kb.hobbyworker.me/tr/">Web sitesi</a> · <a href="https://hobbyworker.me/tr/projects/minikeyboard/">Blog</a> · <a href="mailto:support@hobbyworker.me">İletişim</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <b>Türkçe</b> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Küçük USB makro klavyelere tuş ayarlarını yazan bir macOS uygulamasıdır. Bu klavyeler, yalnızca tek bir döner düğmesi
olandan 21 tuşlu olana kadar çeşitli biçimlerde ve en fazla dört döner düğmeyle satılır. Her tuş ve döner düğme eylemi
(sola döndürme, basma, sağa döndürme) için 1–3 numaralı katmanlarda tuş vuruşları, bir medya tuşu ya da bir fare eylemi
atar; klavyenin aydınlatmasını da ayarlar.

<p align="center"><img src="../.github/devices.png" width="560" alt="İki küçük USB makro klavye: altı tuş ve bir döner düğme, on iki tuş ve iki döner düğme"></p>

| Klavye | Düzen | Geri okuma | Gecikme | Aydınlatma | Denendi |
|---|---|---|---|---|---|
| `1189:8890` | sizin belirlediğiniz — tuşlar (en fazla 12), satır başına tuş, döner düğmeler (en fazla 2) | hayır | yok | üç mod | evet — 6 tuş ve bir döner düğme |
| üretici `1189` veya `514C`, ürün `8840` · `8842` · `8830`–`8833` · `8850` · `8851`, yeni firmware | klavyenin bildirdiğine göre — 26 düzen | bağlanınca | her tuş vuruşundan önce | bir mod ve 1–16 numaralı tuşların her biri için bir renk | evet — `514C:8850`, 12 tuş ve 2 döner düğme |
| aynıları, eski firmware | klavyenin bildirdiğine göre | bağlanınca | tuş başına bir | bir renk ve bir mod | hayır |
| aynıları, türünü bildirmeyenler | sizin seçtiğiniz — 26 düzen | hayır | yok | bir renk ve bir mod | hayır |

`1189:8890`, üreticinin “MINI KeyBoard” adlı Windows aracının desteklediği klavyedir; diğerleri ise üreticinin
“MINI_KEYBOARD” adlı çok platformlu uygulamasının aradığı klavyelerdir. Uygulama her iki aracın komutlarını kullanır.
İkinci türdeki klavyelerin çoğu kaç tuşu ve döner düğmesi olduğunu ve hangi firmware’i çalıştırdığını bildirir; uygulama
da düzeni üreticinin uygulamasının çizeceği şekilde çizer. Bunu bildirmeyen bir klavye için o düzenlerden sizin seçtiğiniz
kullanılır. Üreticinin uygulaması `1189:8890` klavyesini tanımaz, kendi aracı da bir şekil çizmez; bu yüzden gerçek şekli
bilinmez. Kaç tuşu ve döner düğmesi olduğunu ve bir satırda kaç tuş bulunduğunu uygulamaya siz söylersiniz, uygulama da
bunları düzgün bir dizilişle çizer.

Uygulama 22 dilde kullanılabilir: İngilizce, Korece, Japonca, Çince (Basitleştirilmiş ve Geleneksel), Almanca, İspanyolca
(İspanya ve Latin Amerika), Fransızca, İtalyanca, Felemenkçe, Portekizce (Brezilya ve Portekiz), Lehçe, Rusça, İsveççe,
Türkçe, Endonezce, Vietnamca, Tayca, Hintçe ve Arapça. macOS’un dil ayarlarını izler; diğer dillerde İngilizce görünür.

Bu depodaki kaynak kod MIT lisanslıdır. Dağıtılan uygulamanın bazı parçaları, yani adı ve simgesi, bu kaynak kodda yer
almaz. En üstteki simge yalnızca tanıtım amacıyla gösterilir: MIT lisansının kapsamında değildir ve bu depodan yapılan
derlemelerde bulunmaz.

## macOS, Windows, Linux ve web

MINIKeyboard’un aynı kurallarla yapılmış dört sürümü vardır: aynı komutlar, aynı 22 dil. Üç uygulama aynı klavyeleri destekler; tarayıcıda çalışan web sürümü ise `1189:8890` dışında hepsini destekler.

| Depo | GitHub |
|---|---|
| **MINIKeyboardApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardApple](https://github.com/hobbyworker/MINIKeyboardApple) |
| **MINIKeyboardWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWin](https://github.com/hobbyworker/MINIKeyboardWin) |
| **MINIKeyboardLinux**<br><img alt="Linux" src="https://img.shields.io/badge/Linux-GTK%204%20·%20libadwaita-4A86CF?logo=linux&logoColor=white"> <img alt="Flatpak: x86_64 · aarch64" src="https://img.shields.io/badge/Flatpak-x86__64%20·%20aarch64-4A90D9?logo=flatpak&logoColor=white"> <img alt="Rust" src="https://img.shields.io/badge/Rust-2024-B7410E?logo=rust&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardLinux](https://github.com/hobbyworker/MINIKeyboardLinux) |
| **MINIKeyboardWeb**<br><img alt="Chrome · Edge" src="https://img.shields.io/badge/Chrome%20·%20Edge-WebHID-4285F4?logo=googlechrome&logoColor=white"> <img alt="Windows · macOS · Linux" src="https://img.shields.io/badge/Windows%20·%20macOS%20·%20Linux-5E5CE6"> <img alt="TypeScript · Svelte 5" src="https://img.shields.io/badge/TypeScript-Svelte%205-3178C6?logo=typescript&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWeb](https://github.com/hobbyworker/MINIKeyboardWeb) |

## İndirme

İmzalanmış ve Apple’ın onay sürecinden (notarization) geçmiş uygulama
[Releases](https://github.com/hobbyworker/MINIKeyboardApple/releases) sayfasındadır: `MINIKeyboard-<sürüm>.dmg` dosyasını
açın ve MINIKeyboard’u Uygulamalar klasörüne sürükleyin. Uygulama güncellemeleri kendisi denetler (Ayarlar ▸ Genel);
dilerseniz uygulama menüsünden **Güncellemeleri Denetle…** komutunu da seçebilirsiniz.

## Gereksinimler

- macOS 14.0 (Sonoma) veya sonrası
- `1189:8890` klavyesi hiçbir izin gerektirmez: uygulama, klavyenin yapılandırma arabirimine USB üzerinden doğrudan yazar
  ve yazdıklarınızı asla okumaz. Tek istisna, açık olduğu sürece **Klavyeyle Yaz** özelliğidir.
- Diğer klavyeler, üreticinin uygulamasında olduğu gibi ilk USB arabirimleri üzerinden yapılandırılır. macOS bu arabirimi
  bir klavye olarak gördüğünde, onu bir uygulamaya ancak o uygulamaya Giriş İzleme izni verildikten sonra açar; o zamana
  kadar uygulama bunu bildirir ve Gizlilik ve Güvenlik ayarlarını açmayı önerir.
- Erişilebilirlik izni isteğe bağlıdır: yalnızca **Klavyeyle Yaz** özelliğinin ⌘Tab ve ⌘Space gibi macOS’in kendine
  ayırdığı kısayolları da alması içindir. Uygulama bunu asla kendiliğinden istemez; **Ayarlar ▸ İzinler**, iznin nasıl
  verileceğini macOS sürümünüzün kullandığı adla gösterir.

## Derleme

```sh
make build          # Xcode ile derler (uyarılar hata sayılır)
make package-test   # paketin testleri — uygulama açılmaz
make test           # uygulamanın testleri, uygulamanın kendisinde çalışır
make check          # proje dosyasına bir ekip kimliği girmişse başarısız olur
```

Derleme ve testler Xcode 27.2 ile denendi.

İmzalama ve kimlik ayarları depoda yer almaz. İlk derlemeden önce örnek dosyayı kopyalayın ve kendi Apple Developer ekip
kimliğinizi, uygulama için bir adı ve size ait bir paket kimliğini (bundle ID) girin. Bu dosya olmadan derleme
`Unable to open base configuration reference file ... Signing.xcconfig` hatasıyla durur.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Simge adı isteğe bağlıdır. Simge görseli olmadan uygulama, sistemin genel simgesini alır.

Güncellemeler de isteğe bağlıdır. Uygulama [Sparkle](https://sparkle-project.org) kütüphanesini Swift Package Manager ile
bağlar (Xcode onu ilk derlemede indirir), ancak güncellemeleri yalnızca `Signing.xcconfig` dosyasında hem bir besleme
(`BRAND_FEED_URL`) hem de bu beslemenin EdDSA açık anahtarı (`BRAND_FEED_PUBLIC_KEY`) belirtilmişse denetler. Bunlar
olmadan uygulamanın hiçbir yerinde güncelleme öğesi bulunmaz.

Xcode projeyi açtığında paylaşılan şemadaki (`MINIKeyboard.xcodeproj/xcshareddata/xcschemes/`) ürün adını sizinkiyle
değiştirir. Bu beklenen bir durumdur; bu değişikliği commit etmeniz gerekmez.

Uygulamanın testleri uygulamanın kendisinde çalışır. Testler sürerken uygulama, her zamanki gibi klavyeyi arar ve ona
bağlanır. Paketin testleri sahte nesneler ve simülatör klavyeleri kullanır; hiçbir zaman gerçek bir klavyeyi açmaz.

**Simülatör** menüsü, ilgili klavye elinizde olmadan uygulamayı denemenizi sağlar: bir `1189:8890`, yeni firmware’deki
düzenlerden birini ya da türünü bildirmeyen bir klavyeyi seçin; uygulama, klavye takılıymış gibi aynı komutlarla çalışır,
ama USB’ye hiçbir şey gitmez. Simülatör kullanılırken pencerenin üstündeki turuncu bir çubuk bunu belirtir;
**USB’ye Takılı Klavyeye Dön** ile geri dönülür. Debug derlemeleri her türü sunar (`1189:8890` klavyesinin diğer rapor
kimlikleri, eski firmware). **Pencere ▸ Aygıt Günlüğü**, yazılan her raporu ve gelen her yanıtı gösterir.

## Kullanım

1. Klavyeyi USB ile bağlayın. Uygulama klavyeyi bulur ve ikinci türdeki bir klavyeye türünü sorar; yanıt veren klavye
   hemen okunur.
2. Şeklini bildirmeyen bir klavye için ilk seferde düzeni (üreticinin uygulamasındaki düzenlerden biri ya da `1189:8890`
   için tuş sayısı, satır başına tuş ve döner düğme sayısı) ve klavyenin önünüzde nasıl durduğunu seçmeniz istenir.
   Uygulama ikisini de o USB kimliği için hatırlar. Bunları daha sonra **Şekil…** ve **Döndür** (⌘T) ile
   değiştirebilirsiniz; şeklini bildiren bir klavye yalnızca döndürülebilir.
3. Bir katman seçin, ardından klavye üzerinde tuşu ya da döner düğme eylemini seçin. Bir tuşu ya da döner düğme eylemini
   başka birinin üzerine sürükleyerek ikisinin yerini değiştirin. Birden fazlasını seçmek için boş bir yerden sürükleyin,
   ardından birini sürükleyerek hepsini taşıyın.
4. Ona bir eylem atayın:
   - **Tuşlar** — niteleme tuşlarını (⌃ ⌥ ⇧ ⌘ ve sağdakileri) basılı tutun, ardından tuşlara tıklayın; her tıklama bir
     tuş vuruşu ekler. **Yalnızca Niteleme Tuşları**, tuşu bir niteleme tuşuna dönüştürür. **QWERTY**, tuşları tam
     boyutlu bir klavyedeki gibi, **ABC** ise gruplar hâlinde dizer; yalnızca klavyenin kabul ettiği tuşlara tıklanabilir.
   - **Klavyeyle Yaz**, **QWERTY** ve **ABC** yanında — tuşlara tıklamak yerine kendi klavyenizde basın. Basılı tuttuğunuz
     niteleme tuşları da eklenir; yalnızca niteleme tuşlarına basmak, tuşu bir niteleme tuşuna dönüştürür. Açıkken
     kısayollar uygulamaya değil, tuşa gider. Erişilebilirlik izniyle (bkz. Gereksinimler) ⌘Tab, ⌘Space ve macOS’in kendine
     ayırdığı diğer kısayollar da tuşa gider.
   - **Çoklu Ortam**, **Fare** — tuşun önceki işlevinin yerini alır.
   - **LED** — katmanın ışıkları; yeni firmware’de bir renk vermek için 1–16 numaralı tuşlardan birini seçin.
   - **Gecikme** — beklemeleri saklayan firmware’de.
5. **Kaydet** (⌘S) değişenleri yazar. **Oku** (⌘R), geri okunabilen bir klavyeden üzerindeki ayarları alır.

**Ayarlar** (⌘,) arayüz dilini (22 dilden biri ya da sistemin dili) ve açık ya da koyu görünümü seçmenizi sağlar; Hakkında
bölümünde sürüm ve açık kaynak lisansları yer alır. Bir güncelleme beslemesi varsa (yukarıya bakın),
**Güncellemeleri Denetle…** uygulama menüsünde Ayarlar… öğesinin hemen altında bulunur.

**Ayarlar ▸ Klavyeler** altında, bağladığınız her klavye için seçenekler vardır. Aynı bilgiyi bildiren klavyeler bunları
paylaşır.

**Ayarlar ▸ Klavyeler ▸ Firmware Hatası Önlemleri** altındaki **Aydınlatma değiştirildikten sonra tuş tekrarını önle**
seçeneği varsayılan olarak açıktır. `1189:8890` klavyesinin firmware’i, aydınlatma kaydedildikten sonra bir tuşun ilk tuş
vuruşunu durmadan tekrarlar (üreticinin yazılımında da aynısı olur); bu yüzden uygulama, aydınlatmadan sonra içinde hiç tuş
olmayan bir kaydetme komutu daha gönderir. Seçenek kapalıyken uygulama yalnızca üreticinin yazılımının gönderdiklerini
gönderir. Bu klavye ayrıca çıkarıldığında aydınlatma ayarını da unutur.

`1189:8890` için **F13–F24** ve **Diğer çoklu ortam tuşları**, üreticinin yazılımında olmayan tuşları ekler. Rapor Kimliği
3 olan bir klavyede denenmişlerdir ve orada baştan açıktırlar. Rapor Kimliği 0 ya da 2 olduğunda F13–F24 denenmemiştir ve
başlangıçta kapalıdır; diğer çoklu ortam tuşları ise eklenemez.

Türünü bildiren bir klavyede **İletişim**, uygulamanın onunla nasıl iletişim kuracağını belirler. **Otomatik**, bildirilen
türe uyar ve henüz denenmemiş bir türe iki yolla da sorar; **Eski** ve **Standart** bunlardan birini sabitler. Tuşlar doğru
okunmuyor ya da kaydedilmiyorsa başka bir seçeneği deneyin. Bu ayar **Klavye Bilgileri** (ⓘ) içinde de vardır.

## Yapı

Kurallar yerel bir Swift paketinde, bağımlılıkları içe doğru yönelen üç modülde yer alır; dışa uzanan bir katman derlenmez.

```
Packages/MINIKeyboardKit/
├── Sources/Domain/        klavyeler, eylemler, her düzenin denetimleri ve her klavyenin neleri tutabildiği; depo (repository) protokolleri; kullanım senaryoları (yalnızca Foundation)
├── Sources/DataLayer/     her klavyenin komutları ve denetimlerinin numaraları; klavyeyi bulma ve USB (IOUSBHost) ya da HID (IOHIDDevice) üzerinden yazma; simülatör klavyeleri
├── Sources/Presentation/  görünüm modelleri ve ekranların çizdiği değerler — düzenlerin geometrisi, tuş ve renk tabloları (Observation, SwiftUI yok)
└── Tests/                 Swift Testing — her komutun baytları, düzenler, düzenlemeler, düzenleyici
MINIKeyboard/
├── App/                   uygulamanın giriş noktası ve menüleri, bileşim kökü (composition root — Domain ve DataLayer modüllerini gören tek dosya), güncellemeler (Sparkle), lisanslar
├── Views/                 SwiftUI (yalnızca Presentation modülünü içe aktarır) — klavyenin önünüzde durduğu hâliyle çizimi, eylem sayfaları, düzen sayfası, aygıt günlüğü; Settings/
├── Resources/Licenses/    Ayarlar ▸ Hakkında bölümünde gösterilen açık kaynak lisansları
└── Localizable.xcstrings  en (kaynak), ar, de, es, es-419, fr, hi, id, it, ja, ko, nl, pl, pt-BR, pt-PT, ru, sv, th, tr, vi, zh-Hans, zh-Hant
MINIKeyboard-Info.plist    Xcode’un üretemediği Info.plist anahtarları — Sparkle için besleme ve anahtar, telif hakkı satırı
MINIKeyboardTests/         güncelleme seçeneği, lisanslar ve uygulama menüsü
```

Swift 6 altında sıfır uyarı esastır. Uyarılar kapatılmaz, düzeltilir.

## Sınırlamalar

- Yazma şimdiye kadar iki klavyede denendi: altı tuşlu ve bir döner düğmeli bir `1189:8890` (bu klavyenin tek katmanlı
  olduğu ortaya çıktı: hangi katmana yazılırsa yazılsın aynı yere uygulanır) ve yeni firmware’li, on iki tuşlu ve iki
  döner düğmeli bir `514C:8850`. Diğer klavyelere, üreticilerinin uygulaması nasıl yazıyorsa öyle yazılır; testler
  baytları sabitler, ama henüz hiçbiri denenmedi.
- `1189:8890` ve türünü bildirmeyen klavyeler ayarlarını bildiremez; bu yüzden uygulama yalnızca kendisinde ayarlananları
  gösterir.
- Aynı anda tek bir klavye açıktır. Birden fazla klavye takılıysa bağlantı durumunun yanındaki düğmeyle hangisinin
  açılacağı seçilir; uygulama son seferde seçileni, o yoksa bulduğu ilk klavyeyi (önce `1189:8890`) açar.
- Bir tuşa fareyi hareket ettirme ya da sürükleme atanamaz.
