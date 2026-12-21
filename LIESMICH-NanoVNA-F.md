# EasyVNA-TNG-F – für den Original-NanoVNA-F (Deepelec, HW 2.2)

Dies ist ein Zweig von **EasyVNA-TNG** (OE4JHW) für den **Original-NanoVNA-F** von BH5HNU / Deepelec
(4,3"-Gerät, STM32F103VE, Si5351 + TLV320AIC3204). Geschrieben für **Hardware 2.2**.

> **Status: Release r6. Läuft auf HW 2.2 (DM5CQ). TNX OE4JHW für EasyVNA-TNG!**
> Der Bootloader wird **nie** verändert: Du kommst immer zur Original-Firmware zurück.

## Datei

`firmware/EasyVNA-TNG-F-0.4.9-r6.bin` (156 KB)

**r6:** USB antwortet aus dem USB-Interrupt (r5: Windows setzte das Gerät bei der Anmeldung immer wieder zurück).

**r5:** USB antwortet auch während Wartezeiten, USB-Diagnose unter INFO, „CHARGING“ auch am PC.

**r4:** USB (serielle Schnittstelle für Web-App und PC-Programme) und Lade-Anzeige. Noch nicht auf dem Gerät getestet.

**r3:** über 1080 MHz (23 cm) 10 dB mehr Verstärkung im Empfänger.

**r2:** Helligkeit (10–100 %), Display dimmen nach 1–10 Minuten, RF CHECK bis 1296 MHz, großes „OK“ im Antennenrechner repariert.

**r1:** drei neue Farbthemen (LCARS BRIGHT, AMBER NIGHT, HIGH CONTRAST) statt Schwarz/Weiß, SWR unter 2 in Grün, keine Test-Kennzeichnung mehr.

**Zur Größe:** test1 war 177 KB groß. Der Bootloader des NanoVNA-F hat sie nicht angenommen und die alte
Firmware gestartet. Ab test2 ist das Image kleiner als DipStick (150,5 KB), das auf dem NanoVNA-F schon läuft:
- die 56-px-Schrift fehlt, an ihrer Stelle steht die 44-px-Schrift (Startbild, SINGLE-Frequenz, Kalibrier-Schritt)
- die Befehlszeile (Shell) ist weg – ohne USB wurde sie nicht gebraucht
- kleinere sin/cos-Funktionen (`board/fastmath_f1.c`, Fehler unter 0,000004)

## Vor dem ersten Versuch

1. Original-Firmware von <https://github.com/flyoob/NanoVNA-F/releases> herunterladen
   (in den Release-Notizen steht, welche Version zu HW 2.2 passt).
2. **Einmal die Original-Firmware neu aufspielen** und prüfen, dass das Gerät wieder startet.
   Erst wenn das klappt, EasyVNA-TNG-F probieren.

## Aufspielen

1. Die Datei in **`update.bin`** umbenennen (unter Windows Dateiendungen einblenden, sonst entsteht `update.bin.bin`).
2. Gerät aus. **Mittlere Taste halten**, einschalten. Am PC erscheint ein Laufwerk.
3. `update.bin` auf das Laufwerk kopieren, warten, auswerfen, aus- und wieder einschalten.
4. Beim ersten Start: drei Kreuze antippen (Touch-Kalibrierung), dann IARU-Region und Rufzeichen.

**Zurück zur Original-Firmware:** dieselben Schritte mit der Original-`update.bin` (und `update.all`, falls im Release dabei).

## Was anders ist als auf dem NanoVNA-F V2

| Thema | NanoVNA-F (HW 2.2) |
|---|---|
| Frequenzbereich | 50 kHz – **1,3 GHz** (Si5351 mit Oberwellen). Das 13-cm-Band ist ausgeblendet. |
| Kalibrierung „FULL“ | 50 kHz – 1,3 GHz (HF und VHF/UHF wie gehabt) |
| Messpunkte | 51 / 76 / 101 (64 KB RAM) |
| S21 (Port 2) | über den Codec-Eingang IN1 – so misst auch die Original-Firmware |
| Piepser | PA10 (wie Original), Ruhepegel LOW |
| Akku-Anzeige | HW 2.2: halbe Zellspannung an PC0 (HW 3.x wird automatisch erkannt) |
| USB | ab r4: serielle Schnittstelle (CDC), USB-Takt 49,152 MHz wie die Original-Firmware |
| Laden | „CHARGING“ / „FULL“ unten rechts, erkannt am Spannungssprung (kein Lade-Signal zum Prozessor) |
| Helligkeit | 10 / 25 / 50 / 75 / 100 % (Standard 75 %), Dimmen nach 1–10 min (Standard 5 min) |
| Farbthemen | LCARS COLOR, LCARS BRIGHT, AMBER NIGHT, HIGH CONTRAST, WHITE / BLACK |
| Gutes SWR | unter 2 in Grün |
| Einstellungen | im Flash ab 0x0803C000 (Original-Daten ab 0x08078000 bleiben unberührt) |

## Nach dem Aufspielen prüfen

1. Startet das Gerät? Sind die Farben richtig (nicht invertiert)?
2. SETUP → INFO: Bildschirm-ID, Akkuspannung, **RF CHECK** mit 50-Ω-Last an Port 1 (Werte notieren).
3. Kalibrieren (OPEN, SHORT, LOAD), dann eine bekannte Antenne mit der Original-Firmware vergleichen.
4. HAM-Band 2 m und 70 cm: sind die SWR-Werte plausibel?
5. S21 mit THRU-Kabel Port 1 → Port 2: zeigt es ca. 0 dB?
6. Tasten links / Mitte / rechts und Touch.

## Was geprüft wurde (ohne Gerät)

- Baut ohne Warnung mit `arm-none-eabi-gcc` (`make f1`).
- Programm 155 KB, unter der gemessenen Bootloader-Grenze von 160 KB; Startadresse und Vektortabelle stimmen.
- RAM: 44,9 KB belegt, über 6 KB bleiben für den Stack.
- Alle 71 Bildschirme im PC-Simulator (`make sim-f1`) gezeichnet.
- Die Builds für den NanoVNA-F V2 (Rev.D, Rev.C) bauen weiter unverändert.

## Bauen

```
make f1        # build/EasyVNA-TNG-F-0.4.9.bin (höchstens 160 KB, sonst bricht make ab)
make sim-f1    # Simulator mit 1,3-GHz-Grenze: build/sim_f1 <ordner>
```

## Woher der Code kommt (Quellen)

- **EasyVNA-TNG** von OE4JHW (AlpineRadioWaves), GPL v3: <https://github.com/AlpineRadioWaves/EasyVNA> (Ordner `tng/`)
- **DipStick** von HamRadioDude, GPL v3: <https://github.com/HamRadioDude/NanoVNA-DipStick>
  – Board-Schicht `NANOVNA_F_V2/` (hw.c, startup.c mit den NanoVNA-F-Korrekturen) und
  der NanoVNA-F-Port `NANOVNA_F/` (rf_f1.c, si5351_f.c, aic3204_f.c, f_shim.h; Akku-Erkennung)
- **NanoVNA-F** von BH5HNU / Deepelec, GPL v3: <https://github.com/flyoob/NanoVNA-F>
  – Treiber für Si5351 und TLV320AIC3204, Pinbelegung, Taktplan (12,288 MHz × 6), Bootloader-Adresse, S21 über IN1
- **NanoVNA-D** von DiSlord und **NanoVNA** von edy555 (Kalibrier-Mathematik, über EasyVNA-TNG)

Neu in diesem Zweig (markiert mit „EasyVNA-TNG-F“): S21, Empfänger-Check und Temperatursensor in
`board/rf_f1.c`, Piepser auf PA10, Frequenzgrenze 1,3 GHz in der Oberfläche, Build-Ziele `f1` und `sim-f1`.

Lizenz: GPL v3 oder später (siehe LICENSE).
