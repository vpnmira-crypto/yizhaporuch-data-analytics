# Geschäftsergebnisse und Handlungsempfehlungen – YizhaPoruch (ЇжаПоруч)

**Deutsche Tech Akademie · Abschlussprojekt Data Analytics**  
**Analysezeitraum:** 01.01.2024–31.12.2025  
**Stand:** 01.12.2026  
**Adressaten:** Geschäftsführung, Operations, Marketing und Produktteam

## 1. Management Summary

YizhaPoruch ist ein fiktiver Essenslieferdienst in fünf ukrainischen Städten. Die Analyse zeigt ein starkes, mengengetriebenes Wachstum: 2025 steigt der Bruttobestellwert (GMV) um 60,82 %, während der durchschnittliche Bestellwert nahezu unverändert bleibt. Gleichzeitig werden 28,87 % der ausgelieferten Bestellungen verspätet zugestellt. Verspätungen gehen mit deutlich niedrigeren Kundenbewertungen einher. Im Marketing erzielt der Empfehlungskanal (Referral) die höchste beobachtete Kundenwert-Kosten-Relation unter den Kanälen mit ausgewiesenem CAC. Der neue Checkout zeigt eine höhere beobachtete Konversion; der statistische Test auf Sitzungsebene liefert einen niedrigen p-Wert, muss jedoch wegen der Überschneidung der Testgruppen mit Vorsicht interpretiert werden. Im Modellvergleich zur Lieferzeitprognose erreicht XGBoost einen MAE von 4,18 Minuten gegenüber 8,53 Minuten bei der bisherigen Lieferzeitformel. Ein operativer Pilot steht noch aus.

### Geprüfte Kennzahlen für den Gesamtzeitraum

| Kennzahl | Ergebnis |
|---|---:|
| Bestellungen (bereinigt) | 54.899 |
| Ausgelieferte Bestellungen | 52.655 |
| Stornierte Bestellungen | 2.244 |
| Stornierungsquote | 4,09 % |
| Bruttobestellwert (GMV) | 31.593.547,00 UAH |
| Durchschnittlicher Bestellwert (AOV) | 600,01 UAH |
| Plattformumsatz | 6.687.663,71 UAH |
| Verspätete ausgelieferte Bestellungen | 15.199 |
| Verspätungsquote | 28,87 % |
| Registrierte Kunden (bereinigter Kundenbestand) | 7.000 |
| Kunden mit mindestens einer Bestellung im Analysezeitraum (inkl. Stornierungen) | 6.291 |

**Quellen:** SQL Nr. 47 (finale KPI-Kontrolle), Nr. 35 (Kundenbestand). Umsatzkennzahlen beziehen sich ausschließlich auf ausgelieferte Bestellungen; der Plattformumsatz ist kein Gewinn. Die verwendeten Bereinigungs- und Berechnungsregeln sind in [Datenqualität](data_quality.md) und im [Datenwörterbuch](data_dictionary.md) dokumentiert.

## 2. Antworten auf die acht zentralen Geschäftsfragen

### 2.1 Wie entwickeln sich Bestellungen, Umsatz und Bestellwert? Gibt es saisonale Muster?

**Antwort:** Der GMV steigt 2025 um 60,82 % gegenüber 2024, vor allem aufgrund von 61,03 % mehr ausgelieferten Bestellungen; der AOV sinkt lediglich um 0,13 %, und in beiden Jahren liegt der GMV-Höchstwert im Dezember.

| Kennzahl | 2024 | 2025 | Veränderung |
|---|---:|---:|---:|
| Alle Bestellungen | 21.096 | 33.803 | +60,23 % |
| Ausgelieferte Bestellungen | 20.172 | 32.483 | +61,03 % |
| GMV (UAH) | 12.113.085,00 | 19.480.462,00 | +60,82 % |
| AOV (UAH) | 600,49 | 599,71 | −0,13 % |
| Plattformumsatz (UAH) | 2.562.812,76 | 4.124.850,95 | +60,95 % |
| Stornierungsquote | 4,38 % | 3,90 % | ca. −0,48 Prozentpunkte |

In jedem der zwölf Monate 2025 liegt der GMV über dem jeweiligen Vorjahresmonat. Der Dezember erreicht 1.641.108 UAH (2024) bzw. 2.339.360 UAH (2025). Das spricht für eine erhöhte Nachfrage zum Jahresende; zwei Beobachtungsjahre reichen jedoch nicht aus, um ein langfristig stabiles Saisonmuster nachzuweisen. Die Stornierungsquote sinkt, obwohl die absolute Zahl der Stornierungen von 924 auf 1.320 steigt.

**Empfehlung:** Restaurant- und Kurierkapazitäten insbesondere für das Jahresende vorausschauend planen. Bestellvolumen, AOV, Plattformumsatz und Stornierungsquote gemeinsam überwachen, statt das Wachstum allein am GMV zu messen.

**Nachweis:** SQL Nr. 31 (2.20, Frage 1; Jahreswerte aus 24 Monatszeilen aggregiert), Nr. 47; Tableau: Geschäftsüberblick.

### 2.2 Welche Städte, Küchenarten und Restaurants bringen den höchsten Umsatz?

**Antwort:** Kyiv erzielt mit 2.734.540,88 UAH bzw. 40,89 % den größten Anteil am Plattformumsatz, Pizza führt die Küchenarten mit 1.503.062,00 UAH knapp vor Sushi an, und Big Patty in Kyiv ist mit 162.862,58 UAH das umsatzstärkste einzelne Partnerrestaurant.

| Stadt | GMV (UAH) | Plattformumsatz (UAH) | Umsatzanteil |
|---|---:|---:|---:|
| Kyiv | 12.742.138 | 2.734.540,88 | 40,89 % |
| Lviv | 5.463.625 | 1.165.076,65 | 17,42 % |
| Odesa | 4.861.244 | 1.046.848,57 | 15,65 % |
| Kharkiv | 4.440.117 | 892.262,85 | 13,34 % |
| Dnipro | 4.086.423 | 848.934,76 | 12,69 % |

- Kyiv umfasst 70 von 186 Partnerrestaurants (37,63 %). Dnipro hat trotz des geringsten Plattformumsatzes den höchsten städtischen AOV (656,14 UAH).
- Pizza und Sushi erzielen 22,48 % bzw. 22,45 % des Plattformumsatzes. Sushi liegt beim GMV mit 7.676.211 UAH vor Pizza (7.259.661 UAH).
- Die drei führenden Restaurants nach Plattformumsatz sind Big Patty (162.862,58 UAH), Royal Roll (139.134,50 UAH) und Lucky Khachapuri (123.178,98 UAH), alle in Kyiv. Der GMV-Rang ist davon zu unterscheiden; das Tableau-Top-N-Ranking nach GMV beantwortet eine andere Kennzahlenfrage.

**Empfehlung:** Die wichtigsten Partnerschaften in Kyiv sowie das Pizza- und Sushi-Angebot gezielt weiterentwickeln. Dnipro aufgrund des hohen AOV als möglichen Wachstumsmarkt prüfen; für Investitionsentscheidungen zusätzlich Nachfrage, operative Kosten und Kapazitäten berücksichtigen.

**Nachweis:** SQL Nr. 32 (2.20, Frage 2; fünf Städte, neun Küchenarten und 186 Restaurants, jeweils über den gesamten Zeitraum), Nr. 47; Tableau: Geschäftsüberblick.

### 2.3 Welche Faktoren stehen mit Lieferzeit und Verspätungen in Zusammenhang?

**Antwort:** Besonders auffällig sind Fahrradlieferungen bei Schnee (48,69 Minuten, 71,78 % verspätet), Bestellungen ab 6 km (53,84 Minuten) und Kuriere mit weniger als 60 Tagen Erfahrung (45,71 % verspätet).

| Vergleich | Durchschnittliche Lieferzeit | Verspätungsquote |
|---|---:|---:|
| Fahrrad, klares Wetter | 39,28 Min. | 34,91 % |
| Fahrrad, Regen | 44,07 Min. | 55,99 % |
| Fahrrad, Schnee | 48,69 Min. | 71,78 % |
| Auto, Schnee | 38,80 Min. | 34,99 % |
| Scooter, Schnee | 38,26 Min. | 30,54 % |
| Distanzgruppe 0–2 km | 30,96 Min. | 28,95 % |
| Distanzgruppe 6+ km | 53,84 Min. | 36,08 % |
| Kuriererfahrung unter 60 Tagen | 41,60 Min. | 45,71 % |
| Kuriererfahrung über 180 Tagen | 36,58 Min. | 25,29 % |

Bei Fahrradlieferungen steigt die durchschnittliche Lieferzeit von klarem Wetter zu Schnee um 9,41 Minuten. Die beobachteten Verspätungsquoten sind in den Bestellstunden 12 und 13 Uhr (39,33 % und 38,84 %) sowie 18 bis 20 Uhr (38,19–39,08 %; um 18 Uhr 38,34 %) erhöht. Die Stunden entsprechen der Zeitbasis des SQL-Exports; eine gesonderte Umrechnung in ukrainische Ortszeit ist nicht dokumentiert. Die Vergleiche sind deskriptiv; Entfernungen, Auslastung, Restaurant- und Kuriermerkmale können sich zwischen den Gruppen unterscheiden.

**Empfehlung:** Kapazitäten für die beobachteten Spitzenstunden planen, bei Schnee geeignete Fahrzeuge unter Berücksichtigung der Verkehrssicherheit einsetzen, die Einarbeitung neuer Kuriere verbessern und wetter- bzw. distanzabhängige Lieferzeitpuffer in einem Pilotprojekt testen. Die Verspätungsquote bei unveränderter Definition (0 Minuten Toleranz) als primäre operative Kennzahl verfolgen.

**Nachweis:** SQL Nr. 33 (2.20, Frage 3), Nr. 47; Tableau: Lieferung.

### 2.4 Wie hängen Verspätungen und Wetter mit Bewertungen und Stornierungen zusammen?

**Antwort:** Verspätete Lieferungen erhalten im Mittel 3,35 statt 4,51 Bewertungspunkte, bei mehr als 20 Minuten Verspätung nur 2,56; bei Schnee liegt die Stornierungsquote mit 6,50 % über der Quote bei klarem Wetter (3,96 %).

| Lieferstatus / Verzögerung | Ausgelieferte Bestellungen | Vorhandene Bewertungen | Ø Bewertung |
|---|---:|---:|---:|
| Pünktlich | 37.456 | 16.803 | 4,51 |
| Verspätet (gesamt) | 15.199 | 6.735 | 3,35 |
| 1–10 Min. | 11.915 | 5.315 | 3,45 |
| 11–20 Min. | 2.763 | 1.208 | 3,07 |
| Über 20 Min. | 521 | 212 | 2,56 |

Die Durchschnittsbewertung bei Schnee beträgt 3,78 gegenüber 4,24 bei klarem Wetter. Insgesamt liegen 23.538 Bewertungen vor (44,70 % der ausgelieferten Bestellungen). Fehlende freiwillige Bewertungen können die Ergebnisse verzerren. Von 2.244 Stornierungen entfallen 918 auf `customer_changed_mind`, 653 auf `long_wait`, 344 auf `courier_not_found` und 329 auf `restaurant_closed`. Lange Wartezeiten machen somit 29,10 % aller Stornierungen aus. Wetter- und Bewertungsvergleiche belegen keine Kausalität.

**Empfehlung:** Frühwarnungen für stark verspätungsgefährdete Bestellungen, proaktive Kundenkommunikation und einen Eskalationsprozess bei langen Wartezeiten testen. Besonders bei Schnee Stornierungsquote, Verspätungen über 20 Minuten und Kundenbewertungen überwachen.

**Nachweis:** SQL Nr. 34 (2.20, Frage 4), Nr. 47; Tableau: Lieferung.

### 2.5 Welche Akquisitionskanäle bringen wertvolle Kunden, und wie hoch ist der CAC?

**Antwort:** Referral erzielt bei einem CAC von 100,00 UAH einen beobachteten Plattformumsatz von 1.551,38 UAH je Neukunde, während TikTok mit 364,84 UAH je Neukunde unter seinem CAC von 413,77 UAH liegt.

| Kanal | Kunden gesamt | Neukunden 2024–25 | Bestellungen je Kunde | Plattformumsatz je Neukunde (UAH) | CAC (UAH) | Umsatz / CAC |
|---|---:|---:|---:|---:|---:|---:|
| Referral | 875 | 733 | 13,18 | 1.551,38 | 100,00 | 15,51 |
| Organic | 2.108 | 1.781 | 9,53 | 1.092,71 | – | – |
| Google Ads | 1.529 | 1.306 | 7,82 | 974,47 | 402,95 | 2,42 |
| Instagram | 1.519 | 1.271 | 5,54 | 649,44 | 365,80 | 1,78 |
| TikTok | 969 | 810 | 3,00 | 364,84 | 413,77 | 0,88 |

Der CAC wird aus den erfassten Marketingausgaben 2024–2025 und den Neuregistrierungen desselben Zeitraums berechnet. Für die Gegenüberstellung mit CAC wird der Plattformumsatz je Neukunde derselben Registrierungskohorte aus Nr. 35 verwendet. Die Kennzahlen je Kunde aus dem Gesamtbestand (Nr. 28 bzw. ergänzende Spalten in Nr. 35) sind davon zu unterscheiden. Organic hat keine erfassten Marketingausgaben; ein CAC oder Verhältnis wird deshalb nicht ausgewiesen. Die beobachtete Umsatz-Kosten-Relation ist weder Gewinn noch Customer Lifetime Value (CLV) und berücksichtigt keine vollständigen operativen Kosten oder unterschiedlichen Beobachtungsdauern der Kohorten. Die dokumentierten Lücken in der Marketingzuordnung sind bei Budgetentscheidungen zu beachten.

**Empfehlung:** Referral zunächst in kontrollierten Budgettests ausbauen und TikTok-Kampagnen hinsichtlich Zielgruppe, Akquisitionskosten und Kundenbindung überprüfen. Vor einer größeren Budgetumschichtung Kohorten mit gleicher Beobachtungsdauer, vollständige Marketingkosten und Deckungsbeiträge vergleichen.

**Nachweis:** SQL Nr. 35 (2.20, Frage 5; maßgeblicher Kohortenvergleich), Nr. 28 (2.12; Gesamtbestand); Tableau: Kunden und Marketing.

### 2.6 Erhöhen Gutscheincodes den Bestellwert und die Wiederbestellungen?

**Antwort:** FRIDAY15 weist gegenüber Bestellungen ohne Gutschein einen um 6,39 % höheren durchschnittlichen Warenwert vor Rabatt auf, aber einen niedrigeren tatsächlich gezahlten AOV; nach WELCOME20 bestellen 71,43 % der betrachteten Kunden erneut (einschließlich später stornierter Bestellungen).

| Gutscheincode | Ausgelieferte Bestellungen | Ø Warenwert vor Rabatt (UAH) | AOV (UAH) | Plattformumsatz (UAH) |
|---|---:|---:|---:|---:|
| Ohne Gutschein | 42.175 | 586,27 | 610,45 | 5.916.694,77 |
| WELCOME20 | 3.472 | 597,36 | 520,43 | 143.266,21 |
| FREEDEL | 3.298 | 593,22 | 593,22 | 388.135,27 |
| FRIDAY15 | 2.352 | 623,74 | 552,70 | 123.886,97 |
| SUMMER10 | 1.358 | 614,93 | 577,75 | 115.680,49 |

Von 3.472 Kunden mit ausgeliefertem WELCOME20-Auftrag tätigen 2.480 mindestens eine weitere Bestellung (71,43 %); bei Beschränkung auf weitere ausgelieferte Bestellungen sind es 2.471 (71,17 %). Ohne vergleichbare Kontrollgruppe und einheitliches Beobachtungsfenster ist dies kein Nachweis zusätzlicher Wiederbestellungen durch WELCOME20. Bei FRIDAY15 sind Wochentag und bei SUMMER10 die Laufzeit der Aktion als mögliche Einflussgrößen zu beachten. FREEDEL wird über die Liefergebühr abgebildet; ein Rabattbetrag von null bedeutet nicht, dass die Aktion keine wirtschaftlichen Kosten hat.

Ergänzend zeigt die LEAD-Analyse: Zwischen aufeinanderfolgenden Bestellungen liegen durchschnittlich 19,71 Kalendertage. Bei Teilnehmern des Treueprogramms sind es 17,01 Tage, bei Nichtteilnehmern 20,79 Tage. Grundlage sind 48.608 beobachtete Bestellintervalle (inklusive stornierter Bestellungen); die Unterschiede sind deskriptiv.

**Empfehlung:** Gutscheine anhand von zusätzlichem Plattformumsatz bzw. Deckungsbeitrag und Wiederbestellungen in festgelegten Zeitfenstern bewerten. FRIDAY15 mit vergleichbaren Freitagsbestellungen und WELCOME20 mit vergleichbaren Neukunden ohne Gutschein untersuchen; nach Möglichkeit kontrollierte Experimente einsetzen.

**Nachweis:** SQL Nr. 36 (2.20, Frage 6), Nr. 29 (2.13), Nr. 30 (2.19, ergänzende Wiederbestellungsanalyse); Tableau: Kunden und Marketing.

### 2.7 Soll der neue Checkout für alle Nutzer eingeführt werden?

**Antwort:** Der neue Checkout zeigt bei 32.000 Sitzungen eine Konversion von 12,42 % gegenüber 11,20 % im alten Checkout (+1,22 Prozentpunkte bzw. +10,89 % relativ) und eine um 13 Sekunden kürzere mediane Checkout-Dauer; der ergänzende statistische Test ergibt einen p-Wert von 0,000771. Ein vollständiger Rollout sollte erst nach Prüfung der Gruppenzuweisung und der wirtschaftlichen Auswirkungen beschlossen werden.

| Kennzahl | Control (alt) | Treatment (neu) |
|---|---:|---:|
| Sitzungen | 15.802 | 16.198 |
| Konvertierte Sitzungen | 1.770 | 2.012 |
| Konversion | 11,20 % | 12,42 % |
| AOV konvertierter Sitzungen (UAH) | 576,77 | 569,33 |
| Mediane Checkout-Dauer | 83 Sek. | 70 Sek. |

| Plattform | Control | Treatment | Beobachteter Unterschied (Prozentpunkte) |
|---|---:|---:|---:|
| Android | 11,60 % | 12,07 % | +0,47 |
| iOS | 11,45 % | 13,46 % | +2,02 |
| Web | 9,12 % | 10,39 % | +1,27 |

Die Gruppen sind hinsichtlich der Sitzungsanzahl ungefähr gleich groß. Der größte beobachtete Konversionsanstieg liegt bei iOS. Der AOV konvertierter Sitzungen ist in Treatment um 7,44 UAH niedriger. Differenzen und relative Veränderungen stammen aus den SQL-Ergebnissen bzw. aus deren gerundeten Kennzahlen; Rundungsabweichungen sind möglich.

**Ergänzende statistische Auswertung in Python (Block 4):**

| Kennzahl | Ergebnis |
|---|---:|
| p-Wert des Konversionstests (Chi-Quadrat-Test) | 0,000771 |
| Signifikanzniveau | 5 % |
| Veränderung der medianen Checkout-Dauer | −13 Sek. |
| Durchschnittlicher Bestellwert konvertierter Sitzungen | Kein statistisch signifikanter Unterschied festgestellt |
| Kunden in beiden Testgruppen | 5.293 |
| Potenzielle zusätzliche Bestellungen bei 32.000 Sitzungen | ca. 390 (Szenariorechnung) |

Der p-Wert liegt unter 0,05, ist aufgrund wiederholter Kunden und wechselnder Testvarianten jedoch nur unter Vorbehalt zu interpretieren. Die zusätzlich berechneten kunden-geclusterten Standardfehler berücksichtigen wiederholte Beobachtungen, beseitigen aber keine mögliche Kontamination durch wechselnde Varianten. Die geschätzten 390 zusätzlichen Bestellungen setzen voraus, dass die beobachtete Konversionsdifferenz bei einer vollständigen Umstellung bestehen bleibt. Es handelt sich nicht um tatsächlich erzielte zusätzliche Bestellungen.

**Empfehlung:** Die Gruppenzuweisung prüfen und einen methodisch abgesicherten Test mit konsistenter Variante je Kunde vorbereiten. Anschließend gegebenenfalls einen stufenweisen Rollout durchführen und Konversion, Bestellwert, technische Stabilität und wirtschaftliche Auswirkungen überwachen.

**Nachweis:** SQL Nr. 37 (2.20, Frage 7; Testzeitraum laut Aufgabenstellung 15.10.–30.11.2025) und [Python-Notebook 01](../notebooks/01_eda_tests.ipynb), Aufgaben 4.5–4.9 und 4.17. Die A/B-Test-Tabelle gehört nicht zu den sieben regulären Tableau-Datenquellen.

### 2.8 Wie lässt sich die Lieferzeit genauer vorhersagen?

**Antwort:** XGBoost erzielt im Modellvergleich den geringsten mittleren absoluten Prognosefehler (MAE). Gegenüber der bisherigen Lieferzeitformel sinkt der MAE von 8,53 auf 4,18 Minuten (−50,97 %).

| Kennzahl | Ergebnis |
|---|---:|
| MAE der bisherigen Formel | 8,53 Min. |
| MAE von XGBoost | 4,18 Min. |
| Reduktion des MAE | 50,97 % |
| R² von XGBoost | 0,7923 |
| Neue Bestellungen | 300 |
| Prognostiziert pünktlich | 213 |
| Prognostiziert verspätet | 87 |

Die Modellwahl erfolgt anhand der MAE aus zeitlicher Kreuzvalidierung; die Bestellungen vom 01.10.–31.12.2025 dienen der unabhängigen Testbewertung. Tatsächliche Zubereitungszeiten werden als reguläre Prognosemerkmale ausgeschlossen, da sie erst nach der Bestellung bekannt sind. Für die Prognose neuer Bestellungen wird das gewählte Modell anschließend mit unveränderten Parametern auf allen historischen Trainings- und Testdaten neu trainiert. Historisches Tageswetter dient als Näherung für Wetterprognosen; im operativen Einsatz sind nur zum Prognosezeitpunkt verfügbare Informationen zulässig.

Die vorhergesagten Lieferstatus sind keine gemessenen Lieferergebnisse. Ein geringerer Prognosefehler bedeutet nicht automatisch kürzere Lieferzeiten oder weniger Verspätungen. Die prozentuale MAE-Reduktion entspricht dem Modellvergleich; die absoluten MAE-Werte sind gerundet.

**Empfehlung:** Das Modell zunächst in einem operativen Pilotprojekt testen und die Prognosegüte, Modellstabilität sowie die tatsächliche Servicequalität anhand neuer Lieferungen überwachen. Vor dem Einsatz sind die Verfügbarkeit der Merkmale und die Übertragbarkeit auf reale Daten zu prüfen.

**Nachweis:** [Python-Notebook 02](../notebooks/02_model.ipynb), Block 5.1–5.14; [Modellvergleich](../notebooks/model_comparison.csv) und [Prognosen](../notebooks/predictions.csv).

## 3. Priorisierte Handlungsempfehlungen

Die Prioritäten sind analytische Vorschläge auf Basis der beobachteten Ergebnisse, keine nachgewiesenen zukünftigen Effekte oder zugesagten Zielwerte.

| Priorität | Verantwortlich | Nächste Maßnahme | Grundlage und Erfolgsmessung |
|---|---|---|---|
| 1 – Lieferqualität | Operations | Spitzenstunden besser besetzen, wetterabhängige Disposition und Einarbeitung testen | 28,87 % verspätete Lieferungen; 71,78 % bei Fahrrad und Schnee. Verspätungsquote, Lieferzeit, Stornierungen und Kosten beobachten. |
| 2 – Kundenzufriedenheit | Operations / Customer Service | Frühe Warnungen und Eskalation bei erwarteten Verzögerungen testen | Bewertung 4,51 pünktlich vs. 2,56 bei über 20 Min. Verspätung; 653 Stornierungen wegen langer Wartezeit. Bewertungen und lange Verspätungen beobachten. |
| 3 – Marketingeffizienz | Marketing | Referral kontrolliert ausbauen, TikTok optimieren und Gutscheine gezielt testen | Umsatz/CAC 15,51 (Referral) vs. 0,88 (TikTok); WELCOME20-Wiederbestellquote 71,43 %. Kohortenwert, CAC, Deckungsbeitrag und Wiederbestellungen prüfen. |
| 4 – Checkout | Produktteam | Methodisch abgesicherten Test mit konsistenter Gruppenzuweisung und gegebenenfalls stufenweisen Rollout vorbereiten | +1,22 Prozentpunkte Konversion, −13 Sek. mediane Checkout-Dauer; 5.293 Kunden in beiden Gruppen. Konversion, AOV und technische Kennzahlen absichern. |
| 5 – Wachstum | Geschäftsführung / Operations | Kapazitätsplanung für das Jahresende, starke Partnerschaften sichern | GMV-Wachstum +60,82 %; Kyiv trägt 40,89 % zum Plattformumsatz bei. Umsatz, AOV, Servicequalität und Kosten gemeinsam bewerten. |
| 6 – Lieferzeitprognose | Operations / Data Analytics | XGBoost in einem operativen Pilotprojekt erproben | MAE 4,18 statt 8,53 Min.; Prognosefehler, Modellstabilität und tatsächliche Servicequalität überwachen. |

## 4. Einschränkungen und nächste Analyseschritte

- **Datenqualität:** 179 Bestellzeilen und 25 Kundenzeilen wurden im Rahmen der dokumentierten Bereinigung entfernt. Sechs negative Rabatte wurden normalisiert. Das finale Audit meldet keine festgestellten rechnerischen Abweichungen; NULL-Vergleiche sind davon ausgenommen.
- **Abdeckung:** 163 bereinigte Bestellungen haben keine Wetterzuordnung; 31.361 Bestellungen keine Kundenbewertung (einschließlich Stornierungen). Diese Fälle bleiben in allgemeinen Bestellkennzahlen erhalten. Die Ursachen der in Nr. 33 ausgewiesenen Kategorie `unknown` für Verkehrsmittel sind im vorliegenden Ergebnisexport nicht einzeln aufgeschlüsselt.
- **Interpretation:** Die Zeitreihe umfasst zwei Jahre. Die meisten Gruppenvergleiche sind deskriptiv; sie erlauben keine isolierte kausale Zuordnung von Effekten. Kundenwert und CAC sind keine Gewinn- oder CLV-Kennzahlen.
- **Statistische Absicherung:** Python-Block 4 ist abgeschlossen. Die Tests ergänzen die deskriptiven Ergebnisse zu Lieferung, Bewertungen, Gutscheinen und Checkout. Wiederholte Beobachtungen und mögliche Störfaktoren begrenzen die Aussagekraft; kleine p-Werte sind insbesondere bei Beobachtungsdaten kein Kausalnachweis. Im Checkout-Test waren 5.293 Kunden in beiden Gruppen vertreten. Die Ergebnisse sind deshalb unter Berücksichtigung der Testannahmen zu interpretieren.
- **Lieferzeitprognose:** Python-Block 5 ist abgeschlossen. Die Modellmetriken beschreiben die durchgeführte zeitliche Modellbewertung auf dem fiktiven Datensatz. Die Prognosen für 300 neue Bestellungen sind noch keine beobachteten Lieferergebnisse. Die operative Wirksamkeit und die Übertragbarkeit auf reale Daten sind nicht nachgewiesen; die Verfügbarkeit der Eingangsmerkmale ist vor einem Einsatz zu prüfen.
- **Tableau:** Die drei Dashboards und die Story wurden laut Projektstatus veröffentlicht und getestet. Die vorliegenden SQL-Exporte bilden die numerische Referenz dieses Dokuments; die veröffentlichte Arbeitsmappe wurde für diese Dokumentationsprüfung nicht erneut unabhängig geöffnet. Dashboard-Filter und Verspätungstoleranz können angezeigte Teilmengen verändern.

## 5. Quellen und Reproduzierbarkeit

| SQL-Nr. | Aufgabe / Ergebnisexport | Verwendung |
|---|---|---|
| 28 | 2.12 – Channel Value vs. CAC | Ergänzender Vergleich des gesamten Kundenbestands |
| 29 | 2.13 – Promo Revenue and Repeat | Abgleich der Gutscheingruppen |
| 30 | 2.19 – LEAD Order Details | Bestellintervalle und Kundenbindung |
| 31 | 2.20 – Q1 Monthly KPI | Wachstum und saisonale Muster |
| 32 | 2.20 – Q2 City, Cuisine, Restaurants | Umsatzverteilung und Rankings |
| 33 | 2.20 – Q3 Delivery Factors | Operative Lieferkennzahlen |
| 34 | 2.20 – Q4 Ratings and Cancellations | Kundenzufriedenheit und Stornierungen |
| 35 | 2.20 – Q5 Acquisition Value and CAC | Maßgeblicher Neukundenvergleich |
| 36 | 2.20 – Q6 Promo Effectiveness | Gutscheine und Wiederbestellungen |
| 37 | 2.20 – Q7 A/B Checkout | Deskriptive Testauswertung |
| 38 | 2.3 – Order Amount Discrepancies | Korrektur der Rabattvorzeichen |
| 47 | Final KPI Audit | Maßgebliche Gesamtkennzahlen |

**Python-Nachweise:** [EDA und statistische Tests (Block 4)](../notebooks/01_eda_tests.ipynb), [statistische Ergebnistabelle](../notebooks/statistical_tests.csv), [Lieferzeitprognose (Block 5)](../notebooks/02_model.ipynb), [Modellvergleich](../notebooks/model_comparison.csv), [Prognosen](../notebooks/predictions.csv) und [Bibliotheksversionen](../notebooks/requirements.txt).

Weitere Grundlagen: Aufgabenbeschreibung der Deutsche Tech Akademie, S. 1–5 (Geschäftsfragen, Daten, Metriken), S. 11–13 (SQL), S. 15–18 (Tableau und statistische Tests), S. 19–22 (Prognose und Abgabe); Projekt-Checkliste, insbesondere Abschnitte 3, 4 und 6; [Datenwörterbuch](data_dictionary.md), [Datenqualität](data_quality.md), [ER-Diagramm](er_diagram.png).

**Prüfprinzip:** Die aggregierten Bestell-, GMV- und Plattformumsatzwerte aus Nr. 31, 32 und 36 stimmen mit Nr. 47 überein. Nr. 33 reproduziert die Gesamtzahl ausgelieferter und verspäteter Bestellungen in jeder seiner vier Gruppierungen; Nr. 34 reproduziert die entsprechenden Liefer- und Stornierungszahlen. Die Bestellzahlen aus Nr. 35 stimmen ebenfalls mit Nr. 47 überein. Die jeweiligen Segmentierungsarten sind alternative Aufteilungen derselben Grundgesamtheit und dürfen nicht addiert werden. Nr. 38 bestätigt die Korrektur der sechs Rabattvorzeichen. Die Jahreswerte, ausgewählte Differenzen und Anteile wurden aus den bereitgestellten SQL-Ergebnissen berechnet; neue SQL-Abfragen waren dafür nicht erforderlich. Die ergänzenden statistischen Tests und Modellmetriken stammen aus den jeweiligen Python-Notebooks.
