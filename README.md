# EasyVNA-TNG-F 1.0 – EasyVNA-TNG für den Original-NanoVNA-F (Deepelec, HW 2.2)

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

- **Release 1.0** (basiert auf EasyVNA-TNG 0.4.9) – **geprüft auf HW 2.2** (DM5CQ, 21.12.2026).
- HW 3.1 / 3.2 sollten laufen (Hardware-Schicht von DipStick, dort getestet), mit EasyVNA-TNG-F aber noch nicht geprüft – Rückmeldungen willkommen.
- Fehler bitte als Issue melden.

![Farbthemen](doc/nanovna-f/Farbthemen.png)

## Firmware

[`firmware/EasyVNA-TNG-F-1.0.bin`](firmware/EasyVNA-TNG-F-1.0.bin) – 156 KB · Änderungen: [CHANGELOG.md](CHANGELOG.md)

**Aufspielen:** Datei in `update.bin` umbenennen → Gerät aus → mittlere Taste halten und einschalten →
`update.bin` auf das Laufwerk kopieren → auswerfen → aus- und einschalten.
**Zurück:** dasselbe mit der Original-`update.bin` von
[flyoob/NanoVNA-F Releases](https://github.com/flyoob/NanoVNA-F/releases). Der Bootloader wird nie verändert.

> Wichtig: Der Bootloader des NanoVNA-F nimmt höchstens **160 KB** (163.840 Byte) an. Eine größere
> Datei lehnt er ab und startet die alte Firmware weiter. Gemessen mit `tools/sizetest.sh` auf HW 2.2:
> 140, 150, 155, 160 KB angenommen – 165, 170, 176 KB abgelehnt. `make f1` bricht ab, wenn das Image zu groß wird.

Alle Details, Unterschiede zum NanoVNA-F V2 und eine Prüf-Liste: [LIESMICH-NanoVNA-F.md](LIESMICH-NanoVNA-F.md)

## Auf echter Hardware geprüft (NanoVNA-F, Deepelec HW 2.2, DM5CQ)

Für alle, die an EasyVNA, DipStick oder anderen Ports für den Original-NanoVNA-F arbeiten:

| Thema | Ergebnis |
|---|---|
| **Bootloader-Grenze** | `update.bin` bis **163.840 Byte (160 KB)** wird geschrieben; ab 165 KB lehnt er die Datei ab und startet die alte Firmware weiter. Test-Images: `tools/sizetest.sh` |
| Linker-Falle | `.ARM.exidx` landet sonst hinter allen Sektionen – für die Größenprüfung in `.text` legen (`board/link_f1_sizetest.ld`) |
| Display | NT35510, ID `00 80 00`; hochkant 480 × 800 (MADCTL 0 / 0xC0) |
| Empfänger | Pegel in der Tabelle unten; Deepelec-Gain-Tabelle passt bis 435 MHz, über 1080 MHz +10 dB auf beiden Kanälen |
| S21 | über Codec-Eingang IN1 wie die Original-Firmware: THRU zeigt 0 dB |
| Piepser | PA10, Timer 1 Kanal 3, Ruhepegel LOW – SWR-Alarm funktioniert |
| Hintergrundbeleuchtung | PA2, Timer 2 Kanal 3, PSC 71 / ARR 1999 / PWM1 high (wie Original) – Helligkeitsstufen und Dimmen funktionieren |
| Laden | IP5306 hat keine Leitung zum Prozessor; Erkennung am Spannungssprung (Ladegerät) bzw. an den USB-Rahmen (PC) funktioniert |
| **USB** | 49,152 MHz USB-Takt (PLL/1,5) und D+-Pull-up an PC10 wie Original. **Nur gepollt scheitert die Anmeldung** (Code 10, `RST 7 REQ 22 CFG 0`): nach SET_ADDRESS muss die Adresse binnen 2 ms gesetzt sein. **Mit dem USB-Interrupt (IRQ 20) klappt sie:** `RST 2 REQ 20 CFG 1` |

### Empfängerpegel (RF CHECK, HW 2.2, DM5CQ)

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


## Verwandte Projekte und Forks

Alles ein Zweig derselben Familie – voneinander lernen:

| Projekt | Gerät | Hinweis |
|---|---|---|
| [AlpineRadioWaves/EasyVNA](https://github.com/AlpineRadioWaves/EasyVNA) | NanoVNA-H/-H4, NanoVNA-F V2 (`tng/`) | **Basis dieses Forks** (OE4JHW) |
| [AlpineRadioWaves/EasySA](https://github.com/AlpineRadioWaves/EasySA) | tinySA Ultra | Schwesterprojekt für den Spektrumanalysator |
| [HamRadioDude/NanoVNA-DipStick](https://github.com/HamRadioDude/NanoVNA-DipStick) | NanoVNA-H/-H4, F V2, **Original-NanoVNA-F** (`NANOVNA_F/`), LiteVNA | Hardware-Schicht dieses Forks |
| [HamRadioDude/SpecStik](https://github.com/HamRadioDude/SpecStik) | tinySA | DipStick-Idee für den Spektrumanalysator |
| [ukbodypilot/NanoVNA-V2-DipStick](https://github.com/ukbodypilot/NanoVNA-V2-DipStick) | NanoVNA V2_2 / SAA-2N | DipStick-Port |
| [Juanvelo/SAA2-DipStick](https://github.com/Juanvelo/SAA2-DipStick) | SAA-2 / SAA-2N | eigener DipStick-Port |
| [miertink/NanoVNA-V2-DipStick](https://github.com/miertink/NanoVNA-V2-DipStick) | NanoVNA V2 | DipStick-Port |
| [iv3ote/NanoVNA-DipStick-IT](https://github.com/iv3ote/NanoVNA-DipStick-IT) | NanoVNA-H 2,8" | italienische DipStick-Lite-Ausgabe mit RLC-Messung |
| [flyoob/NanoVNA-F](https://github.com/flyoob/NanoVNA-F) | Original-NanoVNA-F | Original-Firmware von BH5HNU / Deepelec |
| [DiSlord/NanoVNA-D](https://github.com/DiSlord/NanoVNA-D) | NanoVNA-H/-H4 | Kalibrier-Mathematik |

## Unterschiede zum NanoVNA-F V2

- 50 kHz – **1,3 GHz** (13-cm-Band ausgeblendet), bis 101 Messpunkte
- S21 über den Codec-Eingang IN1 (wie die Original-Firmware)
- **USB:** serielle Schnittstelle wie bei jedem NanoVNA (VID/PID 0483:5740), 49,152 MHz USB-Takt wie die Original-Firmware, aus dem USB-Interrupt
- 44-px- statt 56-px-Schrift und kleinere sin/cos – damit das Image unter 160 KB bleibt
- eigene Extras: Farbthemen LCARS BRIGHT / AMBER NIGHT / HIGH CONTRAST, SWR unter 2 in Grün, Helligkeit, Dimmen, Lade-Anzeige, RF CHECK bis 1296 MHz

## Bauen

```
make f1        # build/EasyVNA-TNG-F-1.0.bin   (arm-none-eabi-gcc, höchstens 160 KB)
make sim-f1    # PC-Simulator mit 1,3-GHz-Grenze
make           # unverändert: EasyVNA-TNG für den NanoVNA-F V2
```

Alle Änderungen für den NanoVNA-F sind im Code mit `EasyVNA-TNG-F` oder `DT_F1` markiert.
Neue Dateien: `board/rf_f1.c` (erweitert), `board/fastmath_f1.c`, `board/link_f1.ld`, `board/link_f1_sizetest.ld`, `tools/sizetest.sh`, `LIESMICH-NanoVNA-F.md`, `CHANGELOG.md`.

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
