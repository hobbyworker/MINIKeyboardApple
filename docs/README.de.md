<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="App-Symbol"></p>

<h1 align="center">Konfigurator für Makrotastaturen am Mac</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://mini-kb.hobbyworker.me/de/">Website</a> · <a href="https://hobbyworker.me/de/projects/minikeyboard/">Blog</a> · <a href="mailto:support@hobbyworker.me">Kontakt</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <b>Deutsch</b> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Eine macOS-App, die Tastenbelegungen auf kleine USB-Makrotastaturen schreibt – auf die Modelle, die es
vom einzelnen Drehknopf bis zu 21 Tasten und mit bis zu vier Drehknöpfen zu kaufen gibt. Für jede Aktion
einer Taste oder eines Drehknopfs (nach links drehen, drücken, nach rechts drehen) legt sie auf den Ebenen
1–3 Tastendrücke, eine Multimedia-Taste oder eine Mausaktion fest, außerdem die Beleuchtung der Tastatur.

<p align="center"><img src="../.github/devices.png" width="560" alt="Zwei kleine USB-Makrotastaturen: sechs Tasten und ein Drehknopf, zwölf Tasten und zwei Drehknöpfe"></p>

| Tastatur | Anordnung | Auslesen | Verzögerung | Beleuchtung | Getestet |
|---|---|---|---|---|---|
| `1189:8890` | legst du fest – Tasten (bis zu 12), Tasten pro Reihe, Drehknöpfe (bis zu 2) | nein | keine | drei Modi | ja – 6 Tasten und ein Drehknopf |
| Hersteller `1189` oder `514C`, Produkt `8840` · `8842` · `8830`–`8833` · `8850` · `8851`, neuere Firmware | wie die Tastatur sie meldet – 26 Anordnungen | sofort beim Verbinden | vor jedem Tastendruck | ein Modus und eine Farbe für jede der Tasten 1–16 | ja – `514C:8850`, 12 Tasten und 2 Drehknöpfe |
| dieselben, ältere Firmware | wie die Tastatur sie meldet | sofort beim Verbinden | eine pro Taste | eine Farbe und ein Modus | nein |
| dieselben, ohne Angabe ihres Typs | wählst du – 26 Anordnungen | nein | keine | eine Farbe und ein Modus | nein |

Die `1189:8890` ist die Tastatur, mit der das Windows-Tool des Herstellers, „MINI KeyBoard“, arbeitet; die
übrigen sind die, nach denen die plattformübergreifende App des Herstellers, „MINI_KEYBOARD“, sucht. Die App
verwendet die Befehle beider Tools. Die meisten Tastaturen der zweiten Art melden, wie viele Tasten und
Drehknöpfe sie haben und welche Firmware darauf läuft – dann zeichnet die App die Anordnung so, wie die App des
Herstellers sie zeichnen würde. Eine Tastatur, die das nicht meldet, bekommt die Anordnung, die du unter diesen
auswählst. Die App des Herstellers kennt die `1189:8890` nicht, und ihr eigenes Tool zeichnet keine Form, daher
ist ihre tatsächliche Form unbekannt: Du gibst an, wie viele Tasten und Drehknöpfe sie hat und wie viele Tasten
in einer Reihe liegen, und die App zeichnet daraus eine ordentliche Anordnung.

Die App gibt es in 22 Sprachen – Englisch, Koreanisch, Japanisch, Chinesisch (vereinfacht und traditionell), Deutsch,
Spanisch (Spanien und Lateinamerika), Französisch, Italienisch, Niederländisch, Portugiesisch (Brasilien und Portugal),
Polnisch, Russisch, Schwedisch, Türkisch, Indonesisch, Vietnamesisch, Thailändisch, Hindi und Arabisch. Sie folgt den
Spracheinstellungen von macOS; in allen anderen Sprachen erscheint sie auf Englisch.

Der Quellcode in diesem Repository steht unter der MIT-Lizenz. Einige Teile der veröffentlichten App – ihr Name
und ihr Symbol – sind nicht in diesem Quellcode enthalten. Das Symbol ganz oben dient nur der Anschauung: Es
fällt nicht unter die MIT-Lizenz und ist in Builds aus diesem Repository nicht enthalten.

## macOS, Windows, Linux und das Web

MINIKeyboard gibt es in vier Ausgaben nach denselben Regeln – dieselben Befehle, dieselben 22 Sprachen. Die drei Apps nehmen dieselben Tastaturen, die Web-Ausgabe, die im Browser läuft, alle außer der `1189:8890`.

| Repository | GitHub |
|---|---|
| **MINIKeyboardApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardApple](https://github.com/hobbyworker/MINIKeyboardApple) |
| **MINIKeyboardWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWin](https://github.com/hobbyworker/MINIKeyboardWin) |
| **MINIKeyboardLinux**<br><img alt="Linux" src="https://img.shields.io/badge/Linux-GTK%204%20·%20libadwaita-4A86CF?logo=linux&logoColor=white"> <img alt="Flatpak: x86_64 · aarch64" src="https://img.shields.io/badge/Flatpak-x86__64%20·%20aarch64-4A90D9?logo=flatpak&logoColor=white"> <img alt="Rust" src="https://img.shields.io/badge/Rust-2024-B7410E?logo=rust&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardLinux](https://github.com/hobbyworker/MINIKeyboardLinux) |
| **MINIKeyboardWeb**<br><img alt="Chrome · Edge" src="https://img.shields.io/badge/Chrome%20·%20Edge-WebHID-4285F4?logo=googlechrome&logoColor=white"> <img alt="Windows · macOS · Linux" src="https://img.shields.io/badge/Windows%20·%20macOS%20·%20Linux-5E5CE6"> <img alt="TypeScript · Svelte 5" src="https://img.shields.io/badge/TypeScript-Svelte%205-3178C6?logo=typescript&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWeb](https://github.com/hobbyworker/MINIKeyboardWeb) |

## Herunterladen

Die signierte und notarisierte App findest du unter [Releases](https://github.com/hobbyworker/MINIKeyboardApple/releases):
Öffne `MINIKeyboard-<Version>.dmg` und ziehe MINIKeyboard in den Ordner „Programme“. Die App sucht selbst nach
Updates (Einstellungen ▸ Allgemein) – du kannst aber auch im App-Menü **Nach Updates suchen…** wählen.

## Voraussetzungen

- macOS 14.0 (Sonoma) oder neuer
- Die `1189:8890` braucht keine Berechtigung: Die App schreibt direkt über USB auf ihre
  Konfigurationsschnittstelle und liest nie mit, was du tippst. Die einzige Ausnahme ist **Auf Tastatur tippen**,
  solange es aktiv ist.
- Die übrigen Tastaturen werden wie in der App des Herstellers über ihre erste USB-Schnittstelle konfiguriert.
  Hält macOS diese Schnittstelle für eine Tastatur, gibt es sie für eine App erst frei, wenn ihr die
  Eingabeüberwachung erlaubt wurde; bis dahin weist die App darauf hin und bietet an, „Datenschutz & Sicherheit“
  zu öffnen.
- Die Berechtigung „Bedienungshilfen“ ist optional: Nur mit ihr nimmt **Auf Tastatur tippen** auch die
  Kurzbefehle an, die macOS für sich behält, etwa ⌘Tab und ⌘Space. Die App fragt nie von sich aus danach;
  **Einstellungen ▸ Berechtigungen** zeigt, wie du sie erteilst – unter dem Namen, den dein macOS ihr gibt.

## Build

```sh
make build          # Build mit Xcode (Warnungen gelten als Fehler)
make package-test   # Tests des Pakets – die App startet nicht
make test           # Tests der App, mit der App als Host
make check          # schlägt fehl, wenn eine Team-ID in die Projektdatei geraten ist
```

Build und Tests wurden mit Xcode 27.2 geprüft.

Signatur- und Identitätseinstellungen liegen nicht im Repository. Kopiere vor dem ersten Build die Vorlage und
trage deine Team-ID aus dem Apple Developer Program, einen Namen für die App und eine eigene Bundle-ID ein. Ohne
diese Datei bricht der Build bei `Unable to open base configuration reference file ... Signing.xcconfig` ab.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Der Symbolname ist optional. Ohne Symbolgrafik bekommt die App das allgemeine Symbol des Systems.

Auch Updates sind optional. Die App bindet [Sparkle](https://sparkle-project.org) über den Swift Package
Manager ein – Xcode lädt es beim ersten Build –, sucht aber nur dann nach Updates, wenn `Signing.xcconfig`
sowohl einen Feed (`BRAND_FEED_URL`) als auch dessen öffentlichen EdDSA-Schlüssel (`BRAND_FEED_PUBLIC_KEY`)
angibt. Ohne beides gibt es in der App nirgends einen Menüpunkt für Updates.

Wenn Xcode das Projekt öffnet, ersetzt es den Produktnamen im gemeinsamen Schema
(`MINIKeyboard.xcodeproj/xcshareddata/xcschemes/`) durch deinen. Das ist so vorgesehen; du musst die Änderung
nicht committen.

Die Tests der App laufen mit der App selbst als Host. Währenddessen sucht die App wie gewohnt nach der Tastatur
und verbindet sich mit ihr. Die Tests des Pakets verwenden Fakes und simulierte Tastaturen und öffnen nie eine
echte Tastatur.

Im Menü **Simulator** kannst du die App ohne die betreffende Tastatur ausprobieren: Wähle eine `1189:8890`, eine
Anordnung auf der neueren Firmware oder eine Tastatur, die ihren Typ nicht angibt – dann verhält sich die App, als wäre
sie angeschlossen, mit denselben Befehlen, nur dass nichts über USB hinausgeht. Solange eine simulierte Tastatur aktiv ist,
sagt das ein orangefarbener Balken oben im Fenster, und **Zurück zur Tastatur am USB** kehrt zurück. Debug-Builds bieten
jede Art an (die anderen Report-IDs der `1189:8890`, die ältere Firmware). **Fenster ▸ Geräteprotokoll** zeigt jeden
geschriebenen Report und jede Antwort.

## Verwendung

1. Schließe die Tastatur über USB an. Die App findet sie und fragt eine Tastatur der zweiten Art nach ihrem Typ;
   eine, die antwortet, wird sofort ausgelesen.
2. Bei einer Tastatur, die ihre Form nicht angibt, legst du beim ersten Mal die Anordnung fest – eine der
   Anordnungen aus der App des Herstellers, bei der `1189:8890` die Zahl der Tasten, der Tasten pro Reihe und der
   Drehknöpfe – und wie sie vor dir liegt. Die App merkt sich beides für diese USB-ID. Später änderst du das mit
   **Form…** und **Drehen** (⌘T); eine Tastatur, die ihre Form angegeben hat, lässt sich nur drehen.
3. Wähle eine Ebene und dann auf der Tastatur die Taste oder die Drehknopf-Aktion. Zieh eine Taste oder
   Drehknopf-Aktion auf eine andere, um die beiden zu tauschen. Zieh von einer leeren Stelle aus, um mehrere
   auszuwählen, und dann eine davon, um alle zu verschieben.
4. Gib ihr eine Aktion:
   - **Tasten** – Halte Sondertasten gedrückt (⌃ ⌥ ⇧ ⌘ und die rechten), dann klicke auf Tasten; jeder Klick
     fügt einen Tastendruck hinzu. **Nur Sondertasten** macht die Taste zur Sondertaste. **QWERTY** ordnet die
     Tasten wie auf einer Tastatur in voller Größe an, **ABC** in Gruppen; anklicken lassen sich nur Tasten, die
     die Tastatur annimmt.
   - **Auf Tastatur tippen**, neben **QWERTY** und **ABC** – drücke die Tasten auf deiner eigenen Tastatur, statt
     sie anzuklicken. Gehaltene Sondertasten kommen mit, und Sondertasten allein machen die Taste zur
     Sondertaste. Solange es aktiv ist, gehen Kurzbefehle an die Taste, nicht an die App. Mit der Berechtigung
     „Bedienungshilfen“ (siehe Voraussetzungen) gilt das auch für ⌘Tab, ⌘Space und die übrigen, die macOS für
     sich behält.
   - **Multimedia**, **Maus** – ersetzen, was die Taste vorher tat.
   - **LED** – die Beleuchtung der Ebene; bei neuerer Firmware wählst du eine der Tasten 1–16 aus, um ihr eine
     Farbe zu geben.
   - **Verzögerung** – bei Firmware, die Wartezeiten speichert.
5. **Sichern** (⌘S) schreibt, was sich geändert hat. **Lesen** (⌘R) holt bei einer Tastatur, die sich auslesen
   lässt, die aktuellen Einstellungen.

In den **Einstellungen** (⌘,) wählst du die Sprache der Oberfläche (eine der 22 oder die des Systems) und Hell
oder Dunkel; unter „Über“ stehen die Version und die Open-Source-Lizenzen. Mit einem Update-Feed (siehe oben)
steht **Nach Updates suchen…** im App-Menü direkt unter „Einstellungen…“.

**Einstellungen ▸ Tastaturen** enthält Optionen für jede Tastatur, die du schon einmal angeschlossen hast.
Tastaturen, die dasselbe melden, teilen sie sich.

**Tastenwiederholung nach dem Ändern der Beleuchtung verhindern** (**Einstellungen ▸ Tastaturen ▸ Firmware-Fehler
umgehen**) ist standardmäßig aktiviert. Die Firmware der `1189:8890` wiederholt nach dem Sichern der Beleuchtung
das erste Zeichen einer Taste endlos – die Software des Herstellers verhält sich genauso –, darum sendet die App
nach der Beleuchtung noch einen Sicherungsbefehl ohne Taste. Ist die Option deaktiviert, sendet die App nur das,
was auch die Software des Herstellers sendet. Diese Tastatur vergisst ihre Beleuchtung außerdem, wenn man sie
absteckt.

Bei der `1189:8890` fügen **F13–F24** und **Weitere Multimediatasten** Tasten hinzu, die die Software des
Herstellers nicht bietet. Getestet sind sie mit einer Tastatur mit Report-ID 3; dort sind sie von Anfang an
aktiv. Mit Report-ID 0 oder 2 ist F13–F24 nicht getestet und zunächst deaktiviert, und die weiteren
Multimediatasten lassen sich nicht hinzufügen.

Bei einer Tastatur, die ihren Typ meldet, legt **Kommunikation** fest, wie die App mit ihr spricht.
**Automatisch** richtet sich nach dem gemeldeten Typ und fragt einen noch nicht getesteten Typ auf beide Arten
ab; **Älter** und **Standard** legen eine davon fest. Werden Tasten nicht richtig gelesen oder gesichert,
probiere eine andere. Du findest die Option auch unter **Tastaturinformationen** (ⓘ).

## Aufbau

Die Regeln stecken in einem lokalen Swift-Paket, aufgeteilt auf drei Module, deren Abhängigkeiten nach innen
zeigen – eine Schicht, die nach außen greift, lässt sich nicht kompilieren.

```
Packages/MINIKeyboardKit/
├── Sources/Domain/        Tastaturen, Aktionen, die Bedienelemente jeder Anordnung und was jede Tastatur aufnehmen kann; die Repository-Protokolle; Use Cases (nur Foundation)
├── Sources/DataLayer/     die Befehle jeder Tastatur und die Nummern ihrer Bedienelemente; Tastatur finden und über USB (IOUSBHost) oder HID (IOHIDDevice) schreiben; simulierte Tastaturen
├── Sources/Presentation/  View-Models und die Werte, die die Ansichten zeichnen – die Geometrie der Anordnungen, Tasten- und Farbtabellen (Observation, kein SwiftUI)
└── Tests/                 Swift Testing – die Bytes jedes Befehls, die Anordnungen, die Bearbeitungen, der Editor
MINIKeyboard/
├── App/                   Einstiegspunkt und Menüs der App, die Composition Root (die einzige Datei, die Domain und DataLayer kennt), Updates (Sparkle), Lizenzen
├── Views/                 SwiftUI (importiert nur Presentation) – die Tastatur, wie sie liegt, die Aktionsseiten, das Sheet für die Anordnung, das Geräteprotokoll; Settings/
├── Resources/Licenses/    Open-Source-Lizenzen, angezeigt unter Einstellungen ▸ Über
└── Localizable.xcstrings  en (Ausgangstext), ar, de, es, es-419, fr, hi, id, it, ja, ko, nl, pl, pt-BR, pt-PT, ru, sv, th, tr, vi, zh-Hans, zh-Hant
MINIKeyboard-Info.plist    die Info.plist-Schlüssel, die Xcode nicht erzeugen kann – Feed und Schlüssel für Sparkle, die Copyright-Zeile
MINIKeyboardTests/         der Update-Schalter, die Lizenzen und das App-Menü
```

Null Warnungen unter Swift 6 ist der Maßstab. Warnungen werden behoben, nicht abgeschaltet.

## Einschränkungen

- Geschrieben wurde bisher auf zwei Tastaturen: eine `1189:8890` mit sechs Tasten und einem
  Drehknopf – die sich als Tastatur mit nur einer Ebene herausstellte: Egal, auf welche Ebene man
  schreibt, es landet an derselben Stelle – und eine `514C:8850` mit zwölf Tasten und zwei
  Drehknöpfen auf neuerer Firmware. Die übrigen Tastaturen werden so beschrieben, wie die App ihres
  Herstellers sie beschreibt; Tests halten die Bytes fest, aber an einer echten Tastatur wurde noch
  keine davon ausprobiert.
- Die `1189:8890` und Tastaturen, die ihren Typ nicht angeben, können ihre Einstellungen nicht melden; die App
  zeigt daher nur, was in ihr festgelegt wurde.
- Immer nur eine Tastatur ist geöffnet. Sind mehrere angeschlossen, wählt die Schaltfläche neben dem
  Verbindungsstatus, welche; die App öffnet die zuletzt gewählte, sonst die erste, die sie findet –
  eine `1189:8890` zuerst.
- Eine Taste kann weder die Maus bewegen noch etwas ziehen.
