<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Appikon"></p>

<h1 align="center">Konfigurationsverktyg för makrotangentbord på Mac</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://mini-kb.hobbyworker.me/sv/">Webbplats</a> · <a href="https://hobbyworker.me/sv/projects/minikeyboard/">Blogg</a> · <a href="mailto:support@hobbyworker.me">Kontakt</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <b>Svenska</b> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

En macOS-app som skriver tangentinställningar till små USB-makrotangentbord – sådana som säljs med allt från ett
enda vred till 21 tangenter och upp till fyra vred. För varje åtgärd på en tangent eller ett vred (vrid åt vänster,
tryck, vrid åt höger) ställer den in tangenttryckningar, en medietangent eller en musåtgärd på lager 1–3, och
dessutom tangentbordets belysning.

<p align="center"><img src="../.github/devices.png" width="560" alt="Två små USB-makrotangentbord: sex tangenter och ett vred, tolv tangenter och två vred"></p>

| Tangentbord | Layout | Läses tillbaka | Fördröjning | Belysning | Testat |
|---|---|---|---|---|---|
| `1189:8890` | du bestämmer – tangenter (upp till 12), tangenter per rad, vred (upp till 2) | nej | nej | tre lägen | ja – 6 tangenter och ett vred |
| tillverkare `1189` eller `514C`, produkt `8840` · `8842` · `8830`–`8833` · `8850` · `8851`, nyare fast programvara | som tangentbordet anger – 26 layouter | vid anslutning | före varje tangenttryckning | ett läge och en färg för var och en av tangenterna 1–16 | ja – `514C:8850`, 12 tangenter och 2 vred |
| samma, äldre fast programvara | som tangentbordet anger | vid anslutning | en per tangent | en färg och ett läge | nej |
| samma, utan att ange vilken typ det är | du väljer – 26 layouter | nej | nej | en färg och ett läge | nej |

`1189:8890` är det tangentbord som tillverkarens Windows-verktyg ”MINI KeyBoard” hanterar; de övriga är de
tangentbord som tillverkarens plattformsoberoende app ”MINI_KEYBOARD” letar efter. Appen använder båda verktygens
kommandon. De flesta tangentborden av det andra slaget anger hur många tangenter och vred de har och vilken fast
programvara de kör, och då ritar appen samma layout som tillverkarens app skulle rita. Ett tangentbord som inte
anger det får den av layouterna som du väljer. Tillverkarens app känner inte till `1189:8890`, och dess eget verktyg
ritar ingen form, så den verkliga formen är okänd: du anger hur många tangenter och vred det har och hur många
tangenter det är per rad, och appen ritar en prydlig uppställning utifrån det.

Appen finns på 22 språk – engelska, koreanska, japanska, kinesiska (förenklad och traditionell), tyska, spanska
(Spanien och Latinamerika), franska, italienska, nederländska, portugisiska (Brasilien och Portugal), polska, ryska,
svenska, turkiska, indonesiska, vietnamesiska, thailändska, hindi och arabiska – och följer språkinställningarna i
macOS. På andra språk visas den på engelska.

Källkoden i det här arkivet är MIT-licensierad. Några delar av den distribuerade appen ingår inte i den här
källkoden – dess namn och dess ikon. Ikonen högst upp visas bara som referens: den omfattas inte av MIT-licensen,
och byggen från det här arkivet innehåller den inte.

## macOS, Windows, Linux och webben

MINIKeyboard finns i fyra utgåvor som bygger på samma regler – samma kommandon, samma 22 språk. De tre apparna hanterar samma tangentbord; webbutgåvan, som körs i webbläsaren, hanterar alla utom `1189:8890`.

| Arkiv | GitHub |
|---|---|
| **MINIKeyboardApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardApple](https://github.com/hobbyworker/MINIKeyboardApple) |
| **MINIKeyboardWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWin](https://github.com/hobbyworker/MINIKeyboardWin) |
| **MINIKeyboardLinux**<br><img alt="Linux" src="https://img.shields.io/badge/Linux-GTK%204%20·%20libadwaita-4A86CF?logo=linux&logoColor=white"> <img alt="Flatpak: x86_64 · aarch64" src="https://img.shields.io/badge/Flatpak-x86__64%20·%20aarch64-4A90D9?logo=flatpak&logoColor=white"> <img alt="Rust" src="https://img.shields.io/badge/Rust-2024-B7410E?logo=rust&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardLinux](https://github.com/hobbyworker/MINIKeyboardLinux) |
| **MINIKeyboardWeb**<br><img alt="Chrome · Edge" src="https://img.shields.io/badge/Chrome%20·%20Edge-WebHID-4285F4?logo=googlechrome&logoColor=white"> <img alt="Windows · macOS · Linux" src="https://img.shields.io/badge/Windows%20·%20macOS%20·%20Linux-5E5CE6"> <img alt="TypeScript · Svelte 5" src="https://img.shields.io/badge/TypeScript-Svelte%205-3178C6?logo=typescript&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWeb](https://github.com/hobbyworker/MINIKeyboardWeb) |

## Hämta

Den signerade och notariserade appen finns på sidan [Releases](https://github.com/hobbyworker/MINIKeyboardApple/releases):
öppna `MINIKeyboard-<version>.dmg` och dra MINIKeyboard till Program. Appen letar själv efter uppdateringar
(Inställningar ▸ Allmänt) – eller välj **Leta efter uppdateringar…** i appmenyn.

## Krav

- macOS 14.0 (Sonoma) eller senare
- `1189:8890` kräver ingen behörighet: appen skriver direkt till tangentbordets konfigurationsgränssnitt via USB och
  läser aldrig det du skriver. Det enda undantaget är **Skriv på tangentbordet**, medan det är på.
- De övriga tangentborden ställs in via sitt första USB-gränssnitt, precis som tillverkarens app gör. Om macOS
  behandlar gränssnittet som ett tangentbord öppnar systemet det för en app först när appen har tillåtits under
  Övervakning av inmatning; fram till dess talar appen om det och erbjuder sig att öppna Integritet och säkerhet.
- Behörigheten Hjälpmedel är valfri: den behövs bara för att **Skriv på tangentbordet** även ska ta emot
  kortkommandon som macOS behåller för egen del, till exempel ⌘Tab och ⌘Space. Appen ber aldrig om den på eget
  initiativ; **Inställningar ▸ Behörigheter** visar hur du tillåter den, under det namn som din macOS använder.

## Bygga

```sh
make build          # bygg via Xcode (varningar räknas som fel)
make package-test   # paketets tester – appen startas inte
make test           # appens tester, med appen som värd
make check          # misslyckas om ett team-ID har hamnat i projektfilen
```

Byggen och tester har kontrollerats med Xcode 27.2.

Inställningarna för signering och identitet finns inte i arkivet. Innan du bygger första gången kopierar du
exemplet och fyller i ditt team-ID från Apple Developer, ett namn på appen och ett eget paket-ID. Utan den filen
stannar bygget vid `Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Ikonnamnet är valfritt. Utan ikongrafik får appen systemets standardikon.

Uppdateringar är också valfria. Appen länkar [Sparkle](https://sparkle-project.org) via Swift Package Manager –
Xcode hämtar det vid första bygget – men letar bara efter uppdateringar när `Signing.xcconfig` anger både ett flöde
(`BRAND_FEED_URL`) och dess publika EdDSA-nyckel (`BRAND_FEED_PUBLIC_KEY`). Utan dem finns det inget
uppdateringsalternativ någonstans i appen.

När Xcode öppnar projektet skriver det om produktnamnet i det delade schemat
(`MINIKeyboard.xcodeproj/xcshareddata/xcschemes/`) till ditt. Det är väntat, och du behöver inte checka in det.

Appens tester körs med appen själv som värd. Medan de körs letar appen efter tangentbordet och ansluter till det
som vanligt. Paketets tester använder attrapper och simulerade tangentbord och öppnar aldrig något tangentbord.

Med menyn **Simulator** kan du prova appen utan tangentbordet i fråga: välj ett `1189:8890`, en layout med nyare
fast programvara eller ett tangentbord som inte anger vilken typ det är, så beter sig appen som om det vore
anslutet – med samma kommandon, men utan att något skickas till USB. Så länge ett simulerat tangentbord används
visas det med ett orange fält högst upp i fönstret, och **Tillbaka till tangentbordet via USB** tar dig tillbaka.
Debug-byggen erbjuder alla typer (de andra rapport-ID:na för `1189:8890`, äldre fast programvara).
**Fönster ▸ Enhetslogg** visar varje rapport som skrivs och varje svar.

## Använda appen

1. Anslut tangentbordet via USB. Appen hittar det och frågar ett tangentbord av det andra slaget vilken typ det är;
   ett tangentbord som svarar läses in direkt.
2. För ett tangentbord som inte anger sin form frågar appen första gången efter layouten – en av layouterna i
   tillverkarens app, eller för `1189:8890` antal tangenter, tangenter per rad och vred – och hur tangentbordet
   ligger framför dig. Appen kommer ihåg båda för det USB-ID:t. **Form…** och **Rotera** (⌘T) ändrar dem senare;
   ett tangentbord som har angett sin form kan bara roteras.
3. Välj ett lager och sedan tangenten eller vredets åtgärd på tangentbordet. Dra en tangent eller en vredåtgärd till
   en annan för att byta plats på dem. Dra från en tom plats för att markera flera och dra sedan en av dem för att
   flytta alla.
4. Ge den en åtgärd:
   - **Tangenter** – håll ned specialtangenter (⌃ ⌥ ⇧ ⌘ och de högra) och klicka sedan på tangenter; varje klick
     lägger till en tangenttryckning. **Endast specialtangenter** gör tangenten till en specialtangent. **QWERTY**
     visar tangenterna som på ett tangentbord i full storlek, **ABC** i grupper; bara de tangenter som tangentbordet
     tar emot går att klicka på.
   - **Skriv på tangentbordet**, bredvid **QWERTY** och **ABC** – tryck på tangenterna på ditt eget tangentbord i
     stället för att klicka på dem. Specialtangenter som du håller ned följer med, och enbart specialtangenter gör
     tangenten till en specialtangent. Medan det är på går kortkommandon till tangenten, inte till appen. Med
     behörigheten Hjälpmedel (se Krav) gäller det även ⌘Tab, ⌘Space och de andra som macOS behåller för egen del.
   - **Multimedia**, **Mus** – ersätter det som tangenten gjorde tidigare.
   - **LED** – lagrets belysning; med nyare fast programvara markerar du en av tangenterna 1–16 för att ge den en
     färg.
   - **Fördröjning** – med fast programvara som sparar fördröjningar.
5. **Spara** (⌘S) skriver det som har ändrats. **Läs** (⌘R) hämtar det som är lagrat i ett tangentbord som kan
   läsas tillbaka.

I **Inställningar** (⌘,) väljer du gränssnittets språk (ett av de 22 eller systemets) och ljust eller mörkt
utseende, och under Om finns versionen och licenserna för öppen källkod. Med ett uppdateringsflöde (se ovan) finns
**Leta efter uppdateringar…** direkt under Inställningar… i appmenyn.

**Inställningar ▸ Tangentbord** har alternativ för varje tangentbord som du har anslutit. Tangentbord som anger
samma sak delar dem.

Under **Inställningar ▸ Tangentbord ▸ Kringgå fel i fast programvara** finns **Förhindra tangentupprepning efter
ändrad belysning**, som är på som standard. När belysningen har sparats upprepar den fasta programvaran i
`1189:8890` en tangents första tecken i all oändlighet – tillverkarens program gör likadant – så appen skickar
ytterligare en sparning, utan någon tangent, efter belysningen. Om inställningen är av skickar appen exakt det som
tillverkarens program skickar. Det tangentbordet glömmer dessutom sin belysning när det kopplas ur.

För `1189:8890` lägger **F13–F24** och **Fler multimediatangenter** till tangenter som tillverkarens program inte
erbjuder. De har testats på ett tangentbord med rapport-ID 3, där de är på från början. Med rapport-ID 0 eller 2 har
F13–F24 inte testats och är av från början, och de andra multimediatangenterna kan inte läggas till.

För ett tangentbord som anger sin typ bestämmer **Kommunikation** hur appen talar med det. **Automatiskt** följer
den angivna typen och frågar en typ som inte har testats på båda sätten; **Äldre** och **Standard** låser ett av
dem. Prova ett annat alternativ om tangenter inte läses eller sparas rätt. Det finns också i
**Tangentbordsinformation** (ⓘ).

## Struktur

Reglerna finns i ett lokalt Swift-paket, i tre moduler vars beroenden pekar inåt – ett lager som sträcker sig utåt
kompileras inte.

```
Packages/MINIKeyboardKit/
├── Sources/Domain/        tangentbord, åtgärder, kontrollerna i varje layout och vad varje tangentbord kan rymma; repository-protokollen; användningsfall (bara Foundation)
├── Sources/DataLayer/     varje tangentbords kommandon och numren som dess kontroller har; att hitta tangentbordet och skriva via USB (IOUSBHost) eller HID (IOHIDDevice); simulerade tangentbord
├── Sources/Presentation/  vymodeller och värdena som skärmarna ritar – layouternas geometri, tangent- och färgtabeller (Observation, ingen SwiftUI)
└── Tests/                 Swift Testing – byten i varje kommando, layouterna, redigeringarna, redigeraren
MINIKeyboard/
├── App/                   appens startpunkt och menyer, kompositionsroten (den enda filen som ser Domain och DataLayer), uppdateringar (Sparkle), licenser
├── Views/                 SwiftUI (importerar bara Presentation) – tangentbordet så som det ligger, åtgärdssidorna, layoutpanelen, enhetsloggen; Settings/
├── Resources/Licenses/    licenser för öppen källkod, som visas i Inställningar ▸ Om
└── Localizable.xcstrings  en (källa), ar, de, es, es-419, fr, hi, id, it, ja, ko, nl, pl, pt-BR, pt-PT, ru, sv, th, tr, vi, zh-Hans, zh-Hant
MINIKeyboard-Info.plist    Info.plist-nycklarna som Xcode inte kan generera – Sparkles flöde och nyckel, upphovsrättsraden
MINIKeyboardTests/         uppdateringsreglaget, licenserna och appmenyn
```

Noll varningar under Swift 6 är ribban. Varningar åtgärdas, de stängs inte av.

## Begränsningar

- Skrivning har hittills testats på två tangentbord: ett `1189:8890` med sex tangenter och ett vred – som visade sig
  ha ett enda lager: det som skrivs till vilket lager som helst gäller – och ett `514C:8850` med tolv tangenter och
  två vred, med nyare fast programvara. De övriga tangentborden skrivs till på samma sätt som tillverkarens app gör;
  tester låser byten, men inget av dem har testats ännu.
- `1189:8890` och tangentbord som inte anger vilken typ de är kan inte rapportera sina inställningar, så appen visar
  bara det som har ställts in i den.
- Ett tangentbord i taget är öppet. Om flera är anslutna väljer du vilket med knappen bredvid anslutningsstatusen;
  appen öppnar det som valdes senast, eller annars det första den hittar, med `1189:8890` först.
- En tangent kan varken flytta musen eller dra.
