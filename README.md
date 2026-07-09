# 💎 Crystal Empire

Idle-Mining-Game für iOS & Android (Flutter), zweisprachig (Englisch/Deutsch, automatische Erkennung + Umschalter in den Einstellungen).

## Was ist drin?

**3 Währungen:** 💎 Kristalle (Haupt) · 💠 Gems (Premium — aus Erfolgen, Quests, Events; später auch per IAP) · 🔬 Forschungspunkte (aus dem Labor)

**Kern-Gameplay:** Tap-Mechanik mit Krit-Treffern (×10) · 12 Generatoren mit Meilenstein-Boni (×2 bei 10/25/50/100/200/400) · 13 Kristall-Upgrades · Prestige mit Sternenstaub

**Parallele Systeme (Tiefe & Langzeit-Motivation):**
- 🔬 **Forschungslabor** (ab 50K Kristallen): 3 Forschungszweige, 10 Technologien — bleiben nach Prestige erhalten
- 🗺️ **Expeditionen**: 15 Min / 2h / 8h Missionen mit Kristall- und Gem-Beute — der Grund, morgen wieder reinzuschauen
- 📜 **Tägliche Quests**: 3 rotierende Aufgaben pro Tag, belohnen Gems
- 💠 **Gem-Shop**: 5 dauerhafte Premium-Upgrades (überleben Prestige!)
- 🏆 **22 Erfolge**: je +2% Produktion für immer + 2 Gems
- 🎁 Tägliche Belohnung mit Streak · 🌟 Golden-Crystal-Event (Frenzy ×7, Gems, Glücksfund) · Offline-Verdienst (8–24h)

**Engagement-Systeme:**
- 🔥 **Combo-System**: Schnelles Tippen baut bis zu ×3 Multiplikator auf — aktives Spielen lohnt sich
- 🏺 **Artefakt-Sammlung**: 12 Artefakte (Common bis Legendary) auf Expeditionen finden, jedes gibt permanenten Bonus, Duplikate werden zu Gems — Sammelalbum im Mehr-Tab
- 🎖️ **Spieler-Level**: XP durch Schürfen, jedes Level gibt Gems — konstantes Fortschrittsgefühl
- 🎡 **Glücksrad**: Gratis-Dreh alle 12h + Extra-Dreh per Werbung
- 💎 **5 Kristall-Skins**: kaufbar mit Gems (Gem-Sink!)
- 🔴 **Tab-Badges**: Roter Punkt zeigt abholbare Belohnungen — zieht Spieler durch die App
- 👋 **Onboarding-Dialog** beim ersten Start

**Rewarded-Ad-Anlässe (aktuell Platzhalter):** 2x-Boost · Daily verdoppeln · Zeitsprung (+2h) · Offline verdoppeln · Expedition beschleunigen · Glücksrad-Extra-Dreh — 6 natürliche Werbe-Kontaktpunkte, alle freiwillig.

**IAP-Konzept:** Gem-Pakete (siehe `lib/services/iap_service.dart`) — die Gem-Ökonomie ist bereits komplett verdrahtet.

---

## Schritt 1: Flutter installieren

https://docs.flutter.dev/get-started/install → Betriebssystem wählen, Anleitung folgen (inkl. Android Studio). Danach `flutter doctor` ausführen und rote Punkte beheben. Für iOS zusätzlich: Mac mit Xcode.

## Schritt 2: Projekt anlegen und Code einfügen

```bash
flutter create --org com.robinweimer crystal_empire
```

Dann aus diesem Ordner: den kompletten `lib/`-Ordner und die `pubspec.yaml` ins neue Projekt kopieren (vorhandene Dateien überschreiben). Danach im Projektordner: `flutter pub get`

## Schritt 3: Spielen & testen

```bash
flutter run
```

Ziel wählen: eigenes Handy (USB-Debugging), Emulator oder Chrome.

**Test-Checkliste:** Tutorial-Dialog beim ersten Start · Tippen + Combo (schnell tippen!) · Shop (×1/×10, Upgrades, Gem-Shop, Skins) · Labor öffnet ab 50K · Forschung kaufen · Expedition starten & einsammeln (Artefakt-Chance!) · Quests zählen mit · Daily + Glücksrad + Zeitsprung · Golden Crystal nach 30–90 Sek (erster Spawn) · Level-Up-Meldung · Tab-Badges · Offline-Dialog · Prestige ab 10 Mio. · Sprache umschalten (Mehr-Tab)

## Schritt 4: App-Icon & Name

- Icon: `flutter_launcher_icons`-Paket, ein 1024×1024-PNG reicht
- Name: `android:label` in `AndroidManifest.xml`, `CFBundleDisplayName` in `Info.plist` → "Crystal Empire"

## Schritt 5: Google Play (25 $ einmalig)

1. https://play.google.com/console
2. Signatur-Key: https://docs.flutter.dev/deployment/android (Key sichern!)
3. `flutter build appbundle` → `.aab` hochladen
4. Store-Eintrag ausfüllen (Screenshots, Beschreibung EN + DE, Datenschutzerklärung), einreichen

## Schritt 6: Apple App Store (99 $/Jahr, braucht Mac)

1. https://developer.apple.com
2. `ios/Runner.xcworkspace` in Xcode öffnen, Signing einrichten
3. `flutter build ipa` → hochladen → in App Store Connect einreichen
4. Anleitung: https://docs.flutter.dev/deployment/ios

## Schritt 7: Werbung (AdMob)

1. https://admob.google.com → App registrieren → App-ID + Rewarded-Ad-Unit-ID
2. `google_mobile_ads` in `pubspec.yaml` einkommentieren → `flutter pub get`
3. App-ID eintragen — Android (`AndroidManifest.xml`, im `<application>`-Tag):
   ```xml
   <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID"
              android:value="ca-app-pub-DEINE-ID"/>
   ```
   iOS (`Info.plist`): Key `GADApplicationIdentifier`
4. In `lib/services/ad_service.dart` den Platzhalter durch den auskommentierten AdMob-Code ersetzen — alle 5 Werbe-Stellen laufen automatisch darüber
5. Beim Entwickeln NUR Google-Test-IDs verwenden! EU: Consent-Formular in AdMob einrichten (DSGVO)

## Schritt 8: In-App-Käufe

Produkte aus `lib/services/iap_service.dart` in den Store-Konsolen anlegen, `in_app_purchase` aktivieren, nach offiziellem Beispiel verdrahten: https://pub.dev/packages/in_app_purchase — bei Kauf einfach `gems += X`.

Tipp: Erst mit Werbung launchen, IAP in v1.1 nachschieben.

## Weitere Sprache hinzufügen

`lib/i18n/strings.dart`: den kompletten `'en'`-Block kopieren, Sprachcode ändern (z.B. `'es'`), Werte übersetzen, im Dropdown (`more_tab.dart`) einen Eintrag ergänzen. Fertig.

## Ideen für v1.1+

Sound-Effekte (`audioplayers`) · Cloud-Save · Leaderboards (Play Games / Game Center) · saisonale Events · `in_app_review`-Paket für Bewertungen · Push-Notification wenn Expedition fertig (`flutter_local_notifications`)
