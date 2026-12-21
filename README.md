# EasyVNA-TNG-F – EasyVNA-TNG für den Original-NanoVNA-F (Deepelec, HW 2.2)

> **Fork von [AlpineRadioWaves/EasyVNA](https://github.com/AlpineRadioWaves/EasyVNA)** – die Entwicklung
> kommt von dort (OE4JHW, Ordner [`tng/`](https://github.com/AlpineRadioWaves/EasyVNA/tree/main/tng)).
> Bitte Original-EasyVNA und den WebFlasher dort nutzen, wenn du einen NanoVNA-H, -H4 oder NanoVNA-F V2 hast.

Ein weiterer Fork von **EasyVNA-TNG** (OE4JHW) für den **Original-NanoVNA-F** von BH5HNU / Deepelec
(4,3"-Gerät, STM32F103VE, Si5351 + TLV320AIC3204), gemacht für **Hardware 2.2**.
Die Oberfläche ist EasyVNA-TNG, die Hardware-Schicht kommt aus DipStick und der Original-Firmware.

*A fork of [AlpineRadioWaves/EasyVNA](https://github.com/AlpineRadioWaves/EasyVNA) (EasyVNA-TNG) for the original NanoVNA-F by BH5HNU / Deepelec (hardware 2.2). GPL v3.*

**TNX OE4JHW** für EasyVNA-TNG – ohne seine Arbeit gäbe es diese Firmware nicht.

![Start und Menü](doc/nanovna-f/Bildschirme_1_Start_und_Menue.png)

## Status

- **Release r6** – läuft auf HW 2.2 (DM5CQ, 21.12.2026). **USB funktioniert** (Windows: COM-Port ohne Warnung, INFO: `USB CONNECTED`, `CFG 1`).
- Bitte nach dem Aufspielen kalibrieren und eine bekannte Antenne mit der Original-Firmware vergleichen.
- Fehler bitte als Issue melden.

## Firmware

[`firmware/EasyVNA-TNG-F-0.4.9-r6.bin`](firmware/EasyVNA-TNG-F-0.4.9-r6.bin) – 156 KB

**Aufspielen:** Datei in `update.bin` umbenennen → Gerät aus → mittlere Taste halten und einschalten →
`update.bin` auf das Laufwerk kopieren → auswerfen → aus- und einschalten.
**Zurück:** dasselbe mit der Original-`update.bin` von
[flyoob/NanoVNA-F Releases](https://github.com/flyoob/NanoVNA-F/releases). Der Bootloader wird nie verändert.

> Wichtig: Der Bootloader des NanoVNA-F nimmt höchstens **160 KB** (163.840 Byte) an. Eine größere
> Datei lehnt er ab und startet die alte Firmware weiter. Gemessen mit `tools/sizetest.sh` auf HW 2.2:
> 140, 150, 155, 160 KB angenommen – 165, 170, 176 KB abgelehnt. `make f1` bricht ab, wenn das Image zu groß wird.

Alle Details, Unterschiede zum NanoVNA-F V2 und eine Prüf-Liste: [LIESMICH-NanoVNA-F.md](LIESMICH-NanoVNA-F.md)

## Neu in r6

- **USB über den USB-Interrupt (IRQ 20).** Die Diagnose von r5 zeigte `RST 7 REQ 22 CFG 0 … 8006/0100`:
  Windows setzte das Gerät während der Anmeldung immer wieder zurück. Ein nur gepolltes Gerät muss nach
  SET_ADDRESS innerhalb von 2 ms die neue Adresse übernehmen – beim Zeichnen des Bildschirms vergehen aber
  zig Millisekunden ohne Abfrage. Jetzt antwortet USB sofort aus dem Interrupt; die Hauptschleife sperrt
  den Interrupt kurz, wenn sie selbst Daten schiebt.

## Neu in r5

- **USB antwortet jetzt auch während Wartezeiten** (Startbild, Messung, Verstärkungswechsel): `delay_ms` und die
  Empfänger-Warteschleife rufen `usb_poll` auf. r4 wurde als COM-Port erkannt, Windows zeigte aber eine Warnung.
- **USB-Diagnose** unter SETUP → INFO: Resets, Anfragen, SET_CONFIGURATION, STALLs und die letzte Anfrage.
- **Lade-Anzeige am PC:** „CHARGING“ erscheint, sobald der PC USB-Rahmen schickt – auch wenn der Treiber nicht läuft.

## Neu in r4

- **USB:** serielle Schnittstelle (CDC) mit der Befehlszeile von EasyVNA-TNG – für die Web-App von OE4JHW
  und PC-Programme. USB-Takt und D+-Pull-up (PC10) wie in der Original-Firmware.
- **Lade-Anzeige:** unten rechts „CHARGING“ bzw. „FULL“ mit gestreiftem Akku-Symbol.
  Der Lade-Chip (IP5306) meldet sich nicht beim Prozessor (Schaltplan Rev. 2), daher erkennt die Firmware
  das Laden am Spannungssprung des Akkus (≥ 60 mV in 30 s); mit PC-USB-Verbindung immer.

## Neu in r3

- **23 cm:** über 1080 MHz 10 dB mehr Empfänger-Verstärkung auf beiden Kanälen.
  RF CHECK auf HW 2.2 (DM5CQ) zeigte bei 1296 MHz nur 8.868 im Bezugskanal und 326 bei offenem Port
  (von 65.535). Das Verhältnis bleibt gleich, die Messung wird ruhiger.

### RF CHECK auf HW 2.2 (DM5CQ)

| MHz | REF r2 | PORT 50 Ω r2 | PORT offen r2 | REF r3 | PORT offen r3 |
|---|---|---|---|---|---|
| 3,6 | 48.291 | 10 | 7.272 | 48.829 | 7.278 |
| 14,2 | 47.927 | 16 | 7.216 | 48.559 | 7.219 |
| 50 | 46.488 | 56 | 6.966 | 47.012 | 6.971 |
| 145 | 36.826 | 203 | 5.379 | 37.102 | 5.384 |
| 435 | 36.341 | 71 | 4.253 | 36.358 | 4.254 |
| 1296 | 9.331 | 88 | 326 | **29.930** | **1.066** |

r3 hebt bei 1296 MHz beide Kanäle um 10 dB (REF ×3,2, offen ×3,3), alles darunter bleibt gleich.
Nichts übersteuert (Grenze 65.535).

Bis 435 MHz trennt die Brücke offen/50 Ω um 30–57 dB. Bei 1296 MHz sind es nur ~11 dB: 23 cm geht,
aber nur mit frischer Kalibrierung und ohne das Kabel danach zu bewegen.

## Neu in r2

- **Helligkeit** einstellbar: 10 / 25 / 50 / 75 / 100 % (SETUP → SCREEN, wie die Original-Firmware über PA2 / Timer 2).
- **Display dimmen** nach 1 / 2 / 5 / 10 Minuten ohne Bedienung (oder nie); die erste Berührung oder Taste weckt nur auf.
- **RF CHECK** jetzt auch bei **435 MHz** und **1296 MHz**.
- Antennenrechner: das große **„OK“** wird wieder angezeigt (die 120-px-Schrift hat nur Ziffern – auch im Original).
- Bootloader-Grenze gemessen: **160 KB**; `make f1` bricht bei größeren Images ab.

## Neu in r1

- **Farbthemen** (SETUP → SCREEN oder DISPLAY-Ecke): LCARS COLOR, **LCARS BRIGHT**, **AMBER NIGHT**, **HIGH CONTRAST**, WHITE / BLACK.
  Die neuen drei sind überall mindestens 7 : 1 im Kontrast. „Black / White“ ist dafür entfallen.
- **SWR unter 2 wird grün** angezeigt (SINGLE, HAM, MULTI, FREE, SWR-Assistent).
- Keine „Test Build“-Kennzeichnung mehr; INFO zeigt „TNX OE4JHW FOR EASYVNA-TNG!“.

![Farbthemen](doc/nanovna-f/Farbthemen.png)

## Unterschiede zum NanoVNA-F V2

- 50 kHz – **1,3 GHz** (13-cm-Band ausgeblendet), bis 101 Messpunkte
- S21 über den Codec-Eingang IN1 (wie die Original-Firmware)
- **USB** (seit r4): serielle Schnittstelle wie bei jedem NanoVNA (VID/PID 0483:5740), mit 49,152 MHz USB-Takt wie die Original-Firmware
- 44-px-Schrift statt 56 px, keine Shell, kleinere sin/cos – damit das Image klein genug ist

## Bauen

```
make f1        # build/EasyVNA-TNG-F-0.4.9.bin   (arm-none-eabi-gcc)
make sim-f1    # PC-Simulator mit 1,3-GHz-Grenze
make           # unverändert: EasyVNA-TNG für den NanoVNA-F V2
```

Alle Änderungen für den NanoVNA-F sind im Code mit `EasyVNA-TNG-F` oder `DT_F1` markiert.
Neue Dateien: `board/rf_f1.c` (erweitert), `board/fastmath_f1.c`, `board/link_f1.ld`, `LIESMICH-NanoVNA-F.md`.

## Herkunft (Originalquellen)

| Projekt | Autor | Was hier davon steckt |
|---|---|---|
| [AlpineRadioWaves/EasyVNA](https://github.com/AlpineRadioWaves/EasyVNA) (Ordner `tng/`) | OE4JHW | ganze Oberfläche, Kalibrierung, Simulator – **Basis dieses Forks** |
| [HamRadioDude/NanoVNA-DipStick](https://github.com/HamRadioDude/NanoVNA-DipStick) | HamRadioDude | Hardware-Schicht `NANOVNA_F_V2/` und NanoVNA-F-Port `NANOVNA_F/` (rf_f1.c, si5351_f.c, aic3204_f.c), Akku-Erkennung |
| [flyoob/NanoVNA-F](https://github.com/flyoob/NanoVNA-F) | BH5HNU / Deepelec | Si5351- und AIC3204-Treiber, Pinbelegung, Takt, Bootloader-Adresse, S21-Pfad |
| [DiSlord/NanoVNA-D](https://github.com/DiSlord/NanoVNA-D), [ttrftech/NanoVNA](https://github.com/ttrftech/NanoVNA) | DiSlord, edy555 | Kalibrier-Mathematik (über EasyVNA-TNG) |

Stand der Übernahme: EasyVNA Commit [`d0e048e`](https://github.com/AlpineRadioWaves/EasyVNA/commit/d0e048ebeca92433d3244b7001216503d34cd6a4), DipStick Commit [`a83df11`](https://github.com/HamRadioDude/NanoVNA-DipStick/commit/a83df11).

Danke an alle Autoren. Die Original-Beschreibung von EasyVNA-TNG steht in [README-EasyVNA-TNG.md](README-EasyVNA-TNG.md).

## Lizenz

GPL v3 oder später, wie alle Projekte, aus denen dieser Fork stammt (siehe [LICENSE](LICENSE)).

Fork-Pflege: Stefan J. Kaiser DM5CQ / OE8KKS
