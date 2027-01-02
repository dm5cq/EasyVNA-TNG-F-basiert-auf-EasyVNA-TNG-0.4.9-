# Änderungen – EasyVNA-TNG-F

Eigene Versionsnummer des Forks; in Klammern der EasyVNA-TNG-Stand, auf dem er aufbaut.

## 1.1-RC7 (TNG 0.4.9) – 02.01.2027 · Testversion

Noch nicht auf dem Gerät geprüft.

- **THRU direkt nach der Kalibrierung:** Nach SAVE von OPEN/SHORT/LOAD führt der Knopf „NEXT · THRU (S21)“
  gleich zur THRU-Frage im S21-Menü (für den zuletzt benutzten S21-Bereich). BACK im S21-Menü geht ins Hauptmenü.
- **Eigenes Startbild** wie in DipStick DM5CQ: mit `tools/bootbild.html` (deutsch) oder `tools/bootimage.html`
  (englisch) in Chrome oder Edge über USB. Bis 392 × 440 Punkte sichtbar, 16 Farben, 64 KB bei 0x0804C800, derselbe
  Platz und dasselbe Format wie in DipStick: ein dort geladenes Bild erscheint auch hier. Das Rufzeichen steht darunter.
  Neuer USB-Befehl `logo` (begin / w / end / clear).
- **Kleiner:** Drei Stellen (Kabel-Laufzeit, Frequenzeingabe am Tastenfeld und über USB) rechneten mit doppelter
  Genauigkeit und zogen dafür ~2 KB Rechenroutinen ins Programm. Jetzt mit float bzw. ganzen Zahlen, gleiche
  Ergebnisse (Simulator: Kabellänge 12,1 m wie vorher). Die Datei ist 161 KB, kleiner als DipStick V1.0.

## 1.1-RC6 (TNG 0.4.9) – 02.01.2027 · Testversion

- **Eigene Versionsnummer:** Startbild und INFO zeigen nur noch „EasyVNA-TNG-F 1.1“, dazu „FORK BASED ON OE4JHW“
  und „BY DM5CQ / OE8KKS“. Danksagung „TNX OE4JHW FOR EASYVNA-TNG!“ bei den Credits, neu „PORT 2, CAL CHECK: DIPSTICK DM5CQ“.
- Über USB meldet sich das Gerät weiter als „EasyVNA-TNG 0.4.9“ (daran erkennen Web-App und EasyVNA Desktop das Gerät),
  die zweite Zeile nennt EasyVNA-TNG-F mit eigener Nummer.

## 1.1-RC5 (TNG 0.4.9) – 01.01.2027 · Testversion

Noch nicht auf dem Gerät geprüft.

- **SWR-Farben wie in DipStick DM5CQ:** grün bis 1,50, blau bis 2,50, orange bis 2,99, rot ab 3,0.
  - Die **SWR-Kurve** (HAM, FREE) ist jetzt stückweise in diesen Farben und 3 px dick (vorher einfarbig orange, 2 px).
  - Dieselben Farben für alle SWR-Zahlen, die Balken im Mehrband-Scan, die Skala des Zeigerinstruments und den SWR-Balken.
  - Thema AMBER: warmes Gelb statt Blau. Thema WHITE / BLACK: dunkle Töne, die auf Weiß lesbar sind.

## 1.1-RC4 (TNG 0.4.9) – 01.01.2027 · Testversion

Noch nicht auf dem Gerät geprüft.

- **Neue Bänder für DL, OE und HB9** (nur bei IARU-Region 1). Sie stehen in der Bandauswahl nach den
  Amateurfunkbändern (gelbe Kacheln) und sind mit < > im HAM-Bildschirm erreichbar. Nicht im Mehrband-Scan.

  | Name | Frequenz | Hinweis |
  |---|---|---|
  | CB 80 | 26,565–27,405 MHz | 80 Kanäle FM in DL; OE und HB9: Kanal 1–40 (26,965–27,405 MHz) |
  | AIR | 118–137 MHz | Flugfunk |
  | FREENET | 149,01875–149,11875 MHz | nur Deutschland (BNetzA Vfg. 45/2025, gültig bis 30.09.2035) |
  | MARINE | 156,000–162,050 MHz | See- und Binnenschifffahrtsfunk, mit AIS |
  | LPD433 | 433,050–434,790 MHz | LPD, 69 Kanäle; auch LoRa/Meshtastic 433 |
  | PMR446 | 446,0–446,2 MHz | analog und digital |
  | LORA | 863–870 MHz | SRD-Band: MeshCore (869,618 MHz), Meshtastic (869,525 MHz), LoRaWAN |
  | ADS-B | 1080–1100 MHz | Empfangsantennen für 1090 MHz (nur SWR, PORT 2 geht nur bis 1 GHz) |

- Bandauswahl: mit den Diensten 6 Reihen kleinere Kacheln; lange Namen in kleinerer Schrift.

## 1.1-RC3 (TNG 0.4.9) – 01.01.2027 · Testversion (Sicherheits- und Stabilitätsprüfung)

Code-Prüfung von USB, Shell, Flash, Speicher und den neuen Funktionen. Noch nicht auf dem Gerät geprüft.

- **Shell `scan`:** prüfte Start und Stopp nicht. Jetzt wie `sweep`: beide in 50 kHz–1,3 GHz, Start unter Stopp (sonst getauscht).
- **Shell `ecapb`:** eine riesige Zeilenzahl konnte in der Rechnung überlaufen und Zeilen außerhalb des Bildschirms lesen. Behoben.
- **Shell `etap`:** Koordinaten auf den Bildschirm begrenzt, Haltezeit höchstens 10 s.
- **Tote Codec-Verbindung:** Nach 5 fehlgeschlagenen Punkten in Folge keine Wiederholungen mehr. Sonst hätte eine Kalibrierung mit defektem Codec bis zu 5 Minuten hängen können.
- **Kalibrier-Prüfung:** Kommt dieselbe Warnung zweimal (Teil neu gemessen), wird SAVE angeboten („SAVE ANYWAY? ONLY IF SURE“).
  So sperrt eine Fehlmeldung bei ungewöhnlichen Teilen das Gerät nicht. Nie, wenn OPEN und SHORT gleich aussehen.
- Geprüft und in Ordnung: USB-Puffer und Deskriptoren (alle Längen begrenzt), Flash-Schreiben (nur im Datenbereich
  0x0803C000–0x08047000, Bootloader und Original-Einstellungen unberührt), Stack (größte Funktion 264 Byte, ~13 KB frei),
  Frequenzen (rf_set_freq begrenzt selbst auf 50 kHz–1,35 GHz).

## 1.1-RC2 (TNG 0.4.9) – 01.01.2027 · Testversion

Noch nicht auf dem Gerät geprüft.

- **Kalibrier-Prüfung** (aus DipStick DM5CQ): Nach jedem Schritt prüft das Gerät, ob das richtige Teil
  steckt. Sieht ein Schritt falsch aus, misst es ihn einmal selbst nach. Ist er dann noch falsch, zeigt es
  in Rot z. B. „LOAD READS LIKE OPEN · CHECK PART AND CONTACT“, piept zweimal tief und bleibt bei dem Teil,
  das falsch aussieht. Speichern geht erst, wenn alles passt. Das hätte die Last mit kaputtem Mittelstift sofort gefunden.
- **Akku-Warnung:** Unter 15 % (ohne Ladegerät) steht oben in jedem Bildschirm rot „BATTERY LOW“, dazu zwei
  tiefe Pieptöne, alle 5 Minuten wieder. Endet ab 20 % oder beim Laden.
- Simulator: Kalibrier-Teile (OPEN/SHORT/LOAD) mit Messbrücken-Fehlern nachgebildet; Tests für die Last ohne
  Kontakt und für die Akku-Warnung.

## 1.1-RC1 (TNG 0.4.9) – 30.12.2026 · Testversion

Übernimmt die Messtechnik-Erkenntnisse aus dem DipStick-Fork (DipStick DM5CQ V1.0, auf HW 2.2 gemessen).
Noch nicht auf dem Gerät geprüft.

- **PORT 2 wird geweckt.** Auf HW 2.2 ist PORT 2 nach dem Einschalten und nach OPEN/SHORT/LOAD „taub“
  (THRU-Kabel steckt, trotzdem 60 dB Verlust bzw. „0 von 201 Punkten“ bei 900 MHz). Eine kurze Messung im
  2-m-Band (143–147 MHz) weckt ihn. Das passiert jetzt vor jedem S21-Durchlauf und vor THRU/ISO (ca. 0,2 s).
- **S21 nur bis 1 GHz.** Über 1 GHz hört PORT 2 an diesem Gerät nichts Brauchbares. Die S21-Bereiche
  enden bei 1 GHz (800–1000 MHz und 0,05–1000 MHz statt bis 1300 MHz). Der PC-Scan meldet über 1 GHz S21 = 0.
  SWR/S11 an PORT 1 geht weiter bis 1,3 GHz.
- **Messung ohne Daten wird wiederholt** (bis zu 3×), statt als 0 zu zählen. Eine 0 zog in der
  Kalibrierung den Mittelwert um ein Drittel weg.
- **Kalibrierung robuster:** Je Punkt 3 Messungen. Stimmen sie auf 3 % überein, wird gemittelt, sonst nur
  das nächstliegende Paar. Ein gestörter Wert landet so nicht in der Kalibrierung.
- Tipp aus dem DipStick-Test: **Last und THRU-Kabel zuerst mit SETUP › INFO › RF CHECK prüfen.**
  Eine Last ohne Kontakt am Mittelstift sieht aus wie ein offener Port und verdirbt jede Kalibrierung.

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
