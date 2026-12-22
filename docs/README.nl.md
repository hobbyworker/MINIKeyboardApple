<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Appsymbool"></p>

<h1 align="center">Macrotoetsenbord instellen op de Mac</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://mini-kb.hobbyworker.me/nl/">Website</a> · <a href="https://hobbyworker.me/nl/projects/minikeyboard/">Blog</a> · <a href="mailto:support@hobbyworker.me">Contact</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <b>Nederlands</b> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Een macOS-app die toetsinstellingen naar kleine USB-macrotoetsenborden schrijft – de toetsenborden die te koop zijn
met alles van één draaiknop tot 21 toetsen, en met maximaal vier draaiknoppen. Voor elke actie van een toets of
draaiknop (linksom draaien, indrukken, rechtsom draaien) stelt de app op de lagen 1–3 toetsaanslagen, een mediatoets
of een muisactie in, en daarnaast de verlichting van het toetsenbord.

<p align="center"><img src="../.github/devices.png" width="560" alt="Twee kleine USB-macrotoetsenborden: zes toetsen en een draaiknop, twaalf toetsen en twee draaiknoppen"></p>

| Toetsenbord | Indeling | Uitlezen | Vertraging | Verlichting | Getest |
|---|---|---|---|---|---|
| `1189:8890` | stel je zelf in – toetsen (maximaal 12), toetsen per rij, draaiknoppen (maximaal 2) | nee | geen | drie modi | ja – 6 toetsen en een draaiknop |
| fabrikant `1189` of `514C`, product `8840` · `8842` · `8830`–`8833` · `8850` · `8851`, nieuwere firmware | zoals het toetsenbord meldt – 26 indelingen | bij het verbinden | vóór elke toetsaanslag | een modus, en een kleur voor elk van de toetsen 1–16 | ja – `514C:8850`, 12 toetsen en 2 draaiknoppen |
| dezelfde, oudere firmware | zoals het toetsenbord meldt | bij het verbinden | één per toets | een kleur en een modus | nee |
| dezelfde, die hun type niet doorgeven | kies je zelf – 26 indelingen | nee | geen | een kleur en een modus | nee |

De `1189:8890` is het toetsenbord waarmee de Windows-tool ‘MINI KeyBoard’ van de fabrikant werkt; de andere zijn de
toetsenborden waarnaar de platformonafhankelijke app ‘MINI_KEYBOARD’ van de fabrikant zoekt. De app gebruikt de
commando's van beide tools. De meeste toetsenborden van de tweede soort geven door hoeveel toetsen en draaiknoppen
ze hebben en welke firmware erop draait, en dan tekent de app de indeling zoals de app van de fabrikant dat zou doen;
een toetsenbord dat dat niet doorgeeft, krijgt de indeling die je daaruit kiest. De app van de fabrikant kent de
`1189:8890` niet en de eigen tool van dat toetsenbord tekent geen vorm, dus de echte vorm is onbekend: je geeft aan
hoeveel toetsen en draaiknoppen het heeft en hoeveel toetsen er op een rij staan, en de app tekent daar een nette
indeling van.

De app is beschikbaar in 22 talen – Engels, Koreaans, Japans, Chinees (vereenvoudigd en traditioneel), Duits, Spaans
(Spanje en Latijns-Amerika), Frans, Italiaans, Nederlands, Portugees (Brazilië en Portugal), Pools, Russisch, Zweeds,
Turks, Indonesisch, Vietnamees, Thai, Hindi en Arabisch – en volgt de taalinstellingen van macOS. In andere talen
verschijnt de app in het Engels.

De broncode in deze repository valt onder de MIT-licentie. Een paar onderdelen van de uitgebrachte app maken geen
deel uit van deze broncode: de naam en het symbool. Het symbool bovenaan staat er alleen ter illustratie: het valt
niet onder de MIT-licentie en zit niet in builds uit deze repository.

## macOS, Windows, Linux en het web

MINIKeyboard bestaat in vier edities die op dezelfde regels zijn gebouwd – dezelfde commando's, dezelfde 22 talen. De drie apps ondersteunen dezelfde toetsenborden; de webeditie, die in de browser draait, ondersteunt ze allemaal behalve de `1189:8890`.

| Repository | GitHub |
|---|---|
| **MINIKeyboardApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardApple](https://github.com/hobbyworker/MINIKeyboardApple) |
| **MINIKeyboardWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWin](https://github.com/hobbyworker/MINIKeyboardWin) |
| **MINIKeyboardLinux**<br><img alt="Linux" src="https://img.shields.io/badge/Linux-GTK%204%20·%20libadwaita-4A86CF?logo=linux&logoColor=white"> <img alt="Flatpak: x86_64 · aarch64" src="https://img.shields.io/badge/Flatpak-x86__64%20·%20aarch64-4A90D9?logo=flatpak&logoColor=white"> <img alt="Rust" src="https://img.shields.io/badge/Rust-2024-B7410E?logo=rust&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardLinux](https://github.com/hobbyworker/MINIKeyboardLinux) |
| **MINIKeyboardWeb**<br><img alt="Chrome · Edge" src="https://img.shields.io/badge/Chrome%20·%20Edge-WebHID-4285F4?logo=googlechrome&logoColor=white"> <img alt="Windows · macOS · Linux" src="https://img.shields.io/badge/Windows%20·%20macOS%20·%20Linux-5E5CE6"> <img alt="TypeScript · Svelte 5" src="https://img.shields.io/badge/TypeScript-Svelte%205-3178C6?logo=typescript&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWeb](https://github.com/hobbyworker/MINIKeyboardWeb) |

## Downloaden

De ondertekende en genotariseerde app staat op de pagina [Releases](https://github.com/hobbyworker/MINIKeyboardApple/releases):
open `MINIKeyboard-<versie>.dmg` en sleep MINIKeyboard naar de map Apps. De app controleert zelf op updates
(Instellingen ▸ Algemeen) – of kies **Controleer op updates…** in het appmenu.

## Vereisten

- macOS 14.0 (Sonoma) of nieuwer
- De `1189:8890` heeft geen toestemming nodig: de app schrijft rechtstreeks via USB naar de configuratie-interface
  van het toetsenbord en leest nooit mee wat je typt. De enige uitzondering is **Typen op toetsenbord**, zolang dat
  aanstaat.
- De andere toetsenborden worden via hun eerste USB-interface ingesteld, zoals de app van de fabrikant dat doet.
  Als macOS die interface als toetsenbord beschouwt, geeft het systeem hem pas aan een app vrij als die app
  toestemming heeft voor ‘Invoer vastleggen’; tot dan meldt de app dat en biedt hij aan ‘Privacy en beveiliging’ te
  openen.
- De toestemming ‘Toegankelijkheid’ is optioneel: ze dient alleen om **Typen op toetsenbord** ook de toetscombinaties
  te geven die macOS voor zichzelf houdt, zoals ⌘Tab en ⌘Space. De app vraagt er nooit uit zichzelf om;
  **Instellingen ▸ Toestemmingen** laat zien hoe je de toestemming geeft, onder de naam die jouw macOS eraan geeft.

## Bouwen

```sh
make build          # bouwen met Xcode (waarschuwingen zijn fouten)
make package-test   # de tests van het pakket – de app start niet
make test           # de tests van de app, met de app als host
make check          # mislukt als er een team-ID in het projectbestand terecht is gekomen
```

Bouwen en testen zijn gecontroleerd met Xcode 27.2.

Instellingen voor ondertekening en identiteit staan niet in de repository. Kopieer vóór je eerste build het voorbeeld
en vul je eigen team-ID van Apple Developer, een naam voor de app en een eigen bundle-ID in. Zonder dat bestand stopt
de build bij `Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

De symboolnaam is optioneel. Zonder symboolafbeelding krijgt de app het algemene symbool van het systeem.

Ook updates zijn optioneel. De app linkt [Sparkle](https://sparkle-project.org) via Swift Package Manager – Xcode haalt
het op bij de eerste build – maar controleert alleen op updates als `Signing.xcconfig` zowel een feed
(`BRAND_FEED_URL`) als de bijbehorende openbare EdDSA-sleutel (`BRAND_FEED_PUBLIC_KEY`) opgeeft. Zonder die twee is er
nergens in de app iets over updates te vinden.

Als Xcode het project opent, vervangt het de productnaam in het gedeelde schema
(`MINIKeyboard.xcodeproj/xcshareddata/xcschemes/`) door de jouwe. Dat is de bedoeling; je hoeft die wijziging niet te
committen.

De tests van de app draaien met de app zelf als host. Terwijl ze lopen, zoekt de app zoals altijd naar het toetsenbord
en maakt er verbinding mee. De tests van het pakket gebruiken nepobjecten en gesimuleerde toetsenborden, en openen
nooit een echt toetsenbord.

Met het menu **Simulator** probeer je de app uit zonder het toetsenbord in kwestie: kies een `1189:8890`, een
indeling op nieuwere firmware of een toetsenbord dat zijn type niet doorgeeft, en de app gedraagt zich alsof het is
aangesloten – met dezelfde commando's, zonder dat er iets naar USB gaat. Zolang er een gesimuleerd toetsenbord in gebruik is, meldt een oranje
balk boven in het venster dat, en met **Terug naar toetsenbord via USB** keer je terug. Debug-builds bieden elke soort
aan (de andere report-ID's van de `1189:8890`, oudere firmware). **Venster ▸ Apparaatlogboek** toont elk geschreven
report en elk antwoord.

## Gebruik

1. Sluit het toetsenbord aan via USB. De app vindt het en vraagt een toetsenbord van de tweede soort naar zijn type;
   een toetsenbord dat antwoordt, wordt meteen uitgelezen.
2. Bij een toetsenbord dat zijn vorm niet doorgeeft, kies je de eerste keer de indeling – een van de indelingen uit
   de app van de fabrikant, of voor de `1189:8890` het aantal toetsen, toetsen per rij en draaiknoppen – en hoe het
   voor je ligt. De app onthoudt beide voor die USB-ID. Met **Vorm…** en **Roteer** (⌘T) wijzig je ze later; een
   toetsenbord dat zijn vorm heeft doorgegeven, kun je alleen roteren.
3. Kies een laag en daarna op het toetsenbord de toets of de actie van de draaiknop. Sleep een toets of een actie van
   een draaiknop naar een andere om ze om te wisselen. Sleep vanaf een lege plek om er meerdere te selecteren en
   sleep er daarna een van om ze allemaal te verplaatsen.
4. Geef er een actie aan:
   - **Toetsen** – houd speciale toetsen ingedrukt (⌃ ⌥ ⇧ ⌘ en die aan de rechterkant) en klik dan op toetsen; elke
     klik voegt een toetsaanslag toe. **Alleen speciale toetsen** maakt van de toets een speciale toets. **QWERTY**
     legt de toetsen neer zoals op een volledig toetsenbord, **ABC** in groepen; alleen toetsen die het toetsenbord
     ondersteunt, zijn aan te klikken.
   - **Typen op toetsenbord**, naast **QWERTY** en **ABC** – druk op de toetsen van je eigen toetsenbord in plaats
     van erop te klikken. Ingedrukte speciale toetsen gaan mee, en alleen speciale toetsen indrukken maakt er een
     speciale toets van. Zolang dit aanstaat, gaan toetscombinaties naar de toets en niet naar de app. Met de
     toestemming ‘Toegankelijkheid’ (zie Vereisten) geldt dat ook voor ⌘Tab, ⌘Space en de andere die macOS voor
     zichzelf houdt.
   - **Multimedia**, **Muis** – vervangen wat de toets eerst deed.
   - **LED** – de verlichting van de laag; op nieuwere firmware selecteer je een van de toetsen 1–16 om die een kleur
     te geven.
   - **Vertraging** – op firmware die wachttijden onthoudt.
5. **Bewaar** (⌘S) schrijft wat er gewijzigd is. **Lees uit** (⌘R) haalt op wat er op een toetsenbord staat, als dat
   toetsenbord kan worden uitgelezen.

In **Instellingen** (⌘,) kies je de taal van de interface (een van de 22, of die van het systeem) en licht of donker,
en onder ‘Over’ vind je de versie en de opensourcelicenties. Met een updatefeed (zie hierboven) staat **Controleer op
updates…** in het appmenu direct onder ‘Instellingen…’.

**Instellingen ▸ Toetsenborden** heeft opties voor elk toetsenbord dat je hebt aangesloten. Toetsenborden die
hetzelfde doorgeven, delen ze.

Onder **Instellingen ▸ Toetsenborden ▸ Firmwarefouten omzeilen** staat **Voorkom toetsherhaling na het wijzigen van
de verlichting**, standaard ingeschakeld. Nadat de verlichting is bewaard, herhaalt de firmware van de `1189:8890`
eindeloos het eerste teken van een toets – de software van de fabrikant doet hetzelfde – en daarom stuurt de app na
de verlichting nog een bewaaropdracht, zonder toets erin. Als dit is uitgeschakeld, stuurt de app alleen wat de
software van de fabrikant ook stuurt. Dat toetsenbord vergeet bovendien zijn verlichting wanneer je het loskoppelt.

Voor de `1189:8890` voegen **F13–F24** en **Meer multimediatoetsen** toetsen toe die de software van de fabrikant
niet biedt. Ze zijn getest op een toetsenbord met report-ID 3; daar staan ze meteen aan. Met report-ID 0 of 2 is
F13–F24 niet getest en staat het eerst uit, en kunnen de andere multimediatoetsen niet worden toegevoegd.

Voor een toetsenbord dat zijn type doorgeeft, bepaalt **Communicatie** hoe de app ermee praat. **Automatisch** volgt
het doorgegeven type en probeert bij een nog niet getest type beide manieren; **Ouder** en **Standaard** leggen er
een vast. Worden toetsen niet goed uitgelezen of bewaard, probeer dan een andere. Je vindt dit ook in
**Toetsenbordinformatie** (ⓘ).

## Structuur

De regels zitten in een lokaal Swift-pakket, verdeeld over drie modules waarvan de afhankelijkheden naar binnen
wijzen – een laag die naar buiten reikt, compileert niet.

```
Packages/MINIKeyboardKit/
├── Sources/Domain/        toetsenborden, acties, de bedieningselementen van elke indeling en wat elk toetsenbord kan bevatten; de repositoryprotocollen; use cases (alleen Foundation)
├── Sources/DataLayer/     de commando's van elk toetsenbord en de nummers van zijn bedieningselementen; het toetsenbord vinden en schrijven via USB (IOUSBHost) of HID (IOHIDDevice); gesimuleerde toetsenborden
├── Sources/Presentation/  viewmodels en de waarden die de schermen tekenen – de geometrie van de indelingen, toets- en kleurtabellen (Observation, geen SwiftUI)
└── Tests/                 Swift Testing – de bytes van elk commando, de indelingen, de bewerkingen, de editor
MINIKeyboard/
├── App/                   startpunt en menu's van de app, de composition root (het enige bestand dat Domain en DataLayer kent), updates (Sparkle), licenties
├── Views/                 SwiftUI (importeert alleen Presentation) – het toetsenbord zoals het ligt, de actiepagina's, het venster voor de indeling, het apparaatlogboek; Settings/
├── Resources/Licenses/    opensourcelicenties, getoond in Instellingen ▸ Over
└── Localizable.xcstrings  en (bron), ar, de, es, es-419, fr, hi, id, it, ja, ko, nl, pl, pt-BR, pt-PT, ru, sv, th, tr, vi, zh-Hans, zh-Hant
MINIKeyboard-Info.plist    de Info.plist-sleutels die Xcode niet kan genereren – feed en sleutel van Sparkle, de copyrightregel
MINIKeyboardTests/         de updateschakelaar, de licenties en het appmenu
```

Nul waarschuwingen onder Swift 6 is de norm. Waarschuwingen worden opgelost, niet uitgeschakeld.

## Beperkingen

- Schrijven is tot nu toe getest op twee toetsenborden: een `1189:8890` met zes toetsen en een draaiknop – die maar
  één laag bleek te hebben: wat je naar welke laag ook schrijft, komt op dezelfde plek terecht – en een `514C:8850`
  met twaalf toetsen en twee draaiknoppen, op nieuwere firmware. Naar de andere toetsenborden wordt geschreven zoals
  de app van hun fabrikant dat doet; tests leggen de bytes vast, maar op een echt toetsenbord is er nog geen getest.
- De `1189:8890` en toetsenborden die hun type niet doorgeven, kunnen hun instellingen niet melden, dus de app toont
  alleen wat erin is ingesteld.
- Er is steeds één toetsenbord geopend. Zijn er meerdere aangesloten, dan kies je met de knop naast de
  verbindingsstatus welk toetsenbord; de app opent het toetsenbord dat de vorige keer is gekozen, en anders het eerste
  dat hij vindt, waarbij een `1189:8890` voorgaat.
- Een toets kan de muis niet bewegen en ook niet slepen.
