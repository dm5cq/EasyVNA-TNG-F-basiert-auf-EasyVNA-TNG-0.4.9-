# Änderungen – EasyVNA-TNG-F

Eigene Versionsnummer des Forks; in Klammern der EasyVNA-TNG-Stand, auf dem er aufbaut.

## 1.0 (TNG 0.4.9) – 21.12.2026

Erstes stabiles Release für den Original-NanoVNA-F, HW 2.2. Auf dem Gerät geprüft (DM5CQ):
Start, Kalibrierung, SWR-Messung, S21/THRU (0 dB), SWR-Alarm (Piepser), Helligkeit, Dimmen,
Farbthemen, Lade-Anzeige (Ladegerät und PC), USB (COM-Port ohne Warnung).

- Eigene Versionsnummer **1.0**; Startbild „TNG-F 1.0 · TNG 0.4.9“, INFO „EASYVNA-TNG-F 1.0“, Fußzeile „F 1.0“
- USB-Gerätename „EasyVNA-TNG-F NanoVNA-F“ (vorher „… NanoVNA-F V2“); Seriennummer bleibt, damit der COM-Port gleich bleibt
- Die Shell-Antworten `version` und `easy` melden weiter „EasyVNA-TNG 0.4.9“, damit die Web-App das Gerät erkennt
- Dateiname `EasyVNA-TNG-F-1.0.bin`

## Testversionen vor 1.0 (alle 21.12.2026)

- **test1** (177 KB): vom Bootloader abgelehnt – zu groß
- **test2** (148 KB): erster Start auf HW 2.2; 56-px-Schrift durch 44 px ersetzt, Shell aus, kleinere sin/cos

## r6

- **USB über den USB-Interrupt (IRQ 20).** Die Diagnose von r5 zeigte `RST 7 REQ 22 CFG 0 … 8006/0100`:
  Windows setzte das Gerät während der Anmeldung immer wieder zurück. Ein nur gepolltes Gerät muss nach
  SET_ADDRESS innerhalb von 2 ms die neue Adresse übernehmen – beim Zeichnen des Bildschirms vergehen aber
  zig Millisekunden ohne Abfrage. Jetzt antwortet USB sofort aus dem Interrupt; die Hauptschleife sperrt
  den Interrupt kurz, wenn sie selbst Daten schiebt.

## r5

- **USB antwortet jetzt auch während Wartezeiten** (Startbild, Messung, Verstärkungswechsel): `delay_ms` und die
  Empfänger-Warteschleife rufen `usb_poll` auf. r4 wurde als COM-Port erkannt, Windows zeigte aber eine Warnung.
- **USB-Diagnose** unter SETUP → INFO: Resets, Anfragen, SET_CONFIGURATION, STALLs und die letzte Anfrage.
- **Lade-Anzeige am PC:** „CHARGING“ erscheint, sobald der PC USB-Rahmen schickt – auch wenn der Treiber nicht läuft.

## r4

- **USB:** serielle Schnittstelle (CDC) mit der Befehlszeile von EasyVNA-TNG – für die Web-App von OE4JHW
  und PC-Programme. USB-Takt und D+-Pull-up (PC10) wie in der Original-Firmware.
- **Lade-Anzeige:** unten rechts „CHARGING“ bzw. „FULL“ mit gestreiftem Akku-Symbol.
  Der Lade-Chip (IP5306) meldet sich nicht beim Prozessor (Schaltplan Rev. 2), daher erkennt die Firmware
  das Laden am Spannungssprung des Akkus (≥ 60 mV in 30 s); mit PC-USB-Verbindung immer.

## r3

- **23 cm:** über 1080 MHz 10 dB mehr Empfänger-Verstärkung auf beiden Kanälen.
  RF CHECK auf HW 2.2 (DM5CQ) zeigte bei 1296 MHz nur 8.868 im Bezugskanal und 326 bei offenem Port
  (von 65.535). Das Verhältnis bleibt gleich, die Messung wird ruhiger.

## r2

- **Helligkeit** einstellbar: 10 / 25 / 50 / 75 / 100 % (SETUP → SCREEN, wie die Original-Firmware über PA2 / Timer 2).
- **Display dimmen** nach 1 / 2 / 5 / 10 Minuten ohne Bedienung (oder nie); die erste Berührung oder Taste weckt nur auf.
- **RF CHECK** jetzt auch bei **435 MHz** und **1296 MHz**.
- Antennenrechner: das große **„OK“** wird wieder angezeigt (die 120-px-Schrift hat nur Ziffern – auch im Original).
- Bootloader-Grenze gemessen: **160 KB**; `make f1` bricht bei größeren Images ab.

## r1

- **Farbthemen** (SETUP → SCREEN oder DISPLAY-Ecke): LCARS COLOR, **LCARS BRIGHT**, **AMBER NIGHT**, **HIGH CONTRAST**, WHITE / BLACK.
  Die neuen drei sind überall mindestens 7 : 1 im Kontrast. „Black / White“ ist dafür entfallen.
- **SWR unter 2 wird grün** angezeigt (SINGLE, HAM, MULTI, FREE, SWR-Assistent).
- Keine „Test Build“-Kennzeichnung mehr; INFO zeigt „TNX OE4JHW FOR EASYVNA-TNG!“.
