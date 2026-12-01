# Datenqualität und Datenbereinigung – YizhaPoruch

**Deutsche Tech Akademie | Abschlussprojekt Data Analytics**  
**Analysezeitraum:** 01.01.2024–31.12.2025  
**Datenbasis:** fiktiver Essenslieferdienst in fünf ukrainischen Städten  
**Technologie:** Google BigQuery (Sandbox, EU), Google Sheets, Tableau und Python (Jupyter Notebook)  
**Projekt:** `yizhaporuch-final-project` · Dataset: `yizha_poruch`  
**Stand der SQL-Prüfung:** 24.11.2026 · Abschlussdokumentation: 01.12.2026

## 1. Ziel und Vorgehen

Ziel der Datenbereinigung ist eine konsistente und nachvollziehbare Grundlage für die Geschäftskennzahlen, die SQL-Analysen und die Tableau-Dashboards. Die Rohdaten bleiben unverändert. Bereinigungen werden über SQL-Abfragen und die Views `vw_orders_clean` und `vw_customers_clean` umgesetzt. Die Entscheidungen berücksichtigen den fachlichen Kontext: Nicht jeder fehlende Wert ist ein Datenfehler, und nicht jeder statistische Ausreißer ist unplausibel.

Die nachfolgenden Kontrollzahlen beziehen sich auf die dokumentierten SQL-Prüfungen. Die ergänzenden Python-Prüfungen sind gesondert gekennzeichnet. Google Sheets wurde ergänzend für Datenbereinigung und erste Analysen verwendet; dessen Änderungsprotokoll ist separat in der Google-Tabelle geführt. Die dortigen Fallzahlen werden hier nicht mit den SQL-Fallzahlen gleichgesetzt.

## 2. Vollständigkeit des Imports

Die Zeilenanzahlen aller neun Rohdatentabellen stimmen laut SQL-Audit Nr. 41 mit den Vorgaben der Akademie überein. Das Audit Nr. 43 dokumentiert insgesamt 76 Spalten. Die Namen, Reihenfolge und Typkompatibilität der nicht leeren Werte wurden anschließend mit den neun Original-CSV-Dateien abgeglichen.

| Tabelle | Erwartete Zeilen | Importierte Zeilen | Spalten |
| --- | ---: | ---: | ---: |
| `orders` | 55.078 | 55.078 | 21 |
| `customers` | 7.025 | 7.025 | 8 |
| `restaurants` | 186 | 186 | 8 |
| `couriers` | 375 | 375 | 6 |
| `cities` | 5 | 5 | 6 |
| `weather_daily` | 3.798 | 3.798 | 5 |
| `marketing_spend` | 480 | 480 | 4 |
| `ab_test_sessions` | 32.000 | 32.000 | 9 |
| `new_orders` | 300 | 300 | 9 |

Die Datentypen sind im [Datenwörterbuch](data_dictionary.md) dokumentiert. Die Beziehungen sind im [ER-Diagramm](er_diagram.png) dargestellt. Alle neun Basistabellen und beide bereinigten Views sind laut Audit Nr. 40 vorhanden.

## 3. Festgestellte Datenprobleme und Entscheidungen

### 3.1 Duplikate, Wertebereiche und Formate

| Tabelle / Feld | Befund | Betroffene Zeilen | Maßnahme und Begründung |
| --- | --- | ---: | --- |
| `orders.order_id` | Doppelte Bestellungen | 140 | Überzählige Duplikate entfernen; eine Zeile je Bestell-ID behalten, damit Bestellungen und Umsätze nicht mehrfach gezählt werden. |
| `customers.customer_id` | Doppelte Kunden | 25 | Überzählige Duplikate entfernen; eine Zeile je Kunden-ID behalten, um JOIN-bedingte Vervielfachungen zu vermeiden. |
| `orders.distance_km` | Entfernung ≤ 0 oder > 50 km | 20 | Nach der Deduplizierung betroffene Bestellungen ausschließen; die Entfernung liegt außerhalb der zulässigen Grenzen. |
| `orders.delivery_time_min` | Lieferzeit unter 0 oder über 300 Minuten | 19 | Nach der Deduplizierung betroffene Bestellungen ausschließen; fehlende Lieferzeiten bleiben dagegen zulässig. |
| `customers.age` | Alter unter 16 oder über 90 Jahren | 6 (Rohdaten) | Unplausible Altersangaben auf `NULL` setzen; Kundendatensatz erhalten. |
| `customers.city` | Abweichende Schreibweisen / fehlende Übereinstimmung mit dem Städteverzeichnis | 212 (Rohdaten) | Städtenamen standardisieren; anschließend stimmen alle 7.000 bereinigten Kundendatensätze mit dem Städteverzeichnis überein. |
| `orders.payment_method` | Uneinheitliche Groß-/Kleinschreibung und Leerzeichen | Nicht separat beziffert | `LOWER(TRIM(payment_method))` zur Vereinheitlichung verwenden. |
| `orders.discount_uah` | Negativer Rabattbetrag | 6 | Rohwert erhalten; bereinigtes Feld `discount_clean = ABS(discount_uah)` verwenden. |
| `orders.total_uah` | Abweichung von der vorgegebenen Summenformel | 6 | Rabattvorzeichen korrigieren; die sechs Abweichungen sind mit den negativen Rabatten verbunden. Keine zusätzliche Löschung. |

Die Zahlen dürfen nicht pauschal addiert werden: Einige Prüfungen betreffen dieselben Datensätze. Insbesondere sind die sechs negativen Rabatte und die sechs rechnerischen Abweichungen keine zwölf unterschiedlichen Bestellungen. Die 20 ungültigen Entfernungen und 19 ungültigen Lieferzeiten wurden dagegen nach Deduplizierung ohne Überschneidung festgestellt (Audit Nr. 44 und dokumentierte Reproduktion von Nr. 39).

### 3.2 Fehlende Werte

Die Anzahl fehlender Werte in der folgenden Tabelle stammt aus der Rohdatenprüfung (SQL-Aufgabe 2.3); wo der Endstand dokumentiert ist, wird er gesondert angegeben.

| Feld | NULL in Rohdaten | Entscheidung und fachliche Begründung |
| --- | ---: | --- |
| `orders.courier_id` | 344 | Alle 344 Fälle betreffen stornierte Bestellungen. Beibehalten; ein fehlender Kurier ist hier fachlich erklärbar. |
| `orders.promo_code` | 44.091 | Beibehalten; ein fehlender Gutscheincode bedeutet eine Bestellung ohne Gutschein. Für Gruppenvergleiche kann eine eigene Kategorie verwendet werden. |
| `orders.cancel_reason` | 52.829 | Beibehalten; bei nicht stornierten Bestellungen ist kein Stornierungsgrund erforderlich. |
| `orders.prep_time_min` | 2.249 | Beibehalten; keine pauschale Ersetzung durch null Minuten. Bei stornierter Bestellung kann die tatsächliche Zubereitungszeit fehlen. |
| `orders.delivery_time_min` | 2.249 | Beibehalten; bei Stornierungen gibt es keine tatsächliche Lieferzeit. Nach Bereinigung: 2.244 fehlende Werte. |
| `orders.customer_rating` | 31.447 | Beibehalten; Bewertungen sind freiwillig. Durchschnittsbewertungen nur aus vorhandenen Bewertungen berechnen. Nach Bereinigung: 31.361 fehlende Werte. |
| `customers.age` | 382 | Fehlendes Alter bleibt unbekannt; keine pauschale Schätzung für die SQL-Analyse. |
| `customers.gender` | 563 | Fehlende Angaben als `unknown` kennzeichnen, statt Kunden auszuschließen. |
| Wetterzuordnung | 163 Bestellungen ohne Wetterdatensatz (bereinigter Bestand) | Bestellungen für allgemeine Kennzahlen erhalten; bei wetterbezogenen Auswertungen fehlende Wetterinformation getrennt behandeln bzw. aus dem betreffenden Vergleich ausschließen. |

Die Rohdatenzahlen und die Zahlen nach Bereinigung sind aufgrund der unterschiedlichen Grundgesamtheiten nicht direkt vergleichbar.

## 4. Ergebnis der Bereinigung

| Bereinigungsschritt | Bestellungen | Kunden |
| --- | ---: | ---: |
| Rohbestand | 55.078 | 7.025 |
| Nach Entfernung überzähliger Duplikate | 54.938 | 7.000 |
| Ausschluss ungültiger Entfernungen | −20 | — |
| Ausschluss ungültiger Lieferzeiten | −19 | — |
| **Bereinigter Bestand** | **54.899** | **7.000** |
| Insgesamt entfernte Zeilen | 179 | 25 |

Die Änderungen an Textformaten, fehlenden demografischen Angaben und Rabattvorzeichen führen nicht zu weiteren Zeilenverlusten. Die übrigen sieben Rohdatentabellen weisen laut Audit Nr. 44 keine doppelten Schlüssel auf. Beide bereinigten Views haben eindeutige, nicht leere Geschäftsschlüssel.

## 5. Schlüssel und JOIN-Integrität

Die folgenden Ergebnisse stammen aus den dokumentierten SQL-Audits Nr. 45 und 46. Ausgangspunkt sind 54.899 eindeutige bereinigte Bestellungen.

| Verknüpfung | Zeilen danach | Abweichung | Konsequenz |
| --- | ---: | ---: | --- |
| `INNER JOIN` mit rohen Kundendaten | 55.094 | +195 | Ungeeignet: Duplikate vervielfachen Bestellungen. |
| `INNER JOIN` mit bereinigten Kundendaten | 54.899 | 0 | Geeignete Kundenbasis. |
| `INNER JOIN` mit Kurierdaten | 54.555 | −344 | Nicht für allgemeine Geschäftskennzahlen verwenden. |
| `LEFT JOIN` mit Kurierdaten | 54.899 | 0 | Erhält auch Bestellungen ohne Kurierzuordnung. |
| `INNER JOIN` mit Wetterdaten | 54.736 | −163 | Nicht für allgemeine Geschäftskennzahlen verwenden. |
| `LEFT JOIN` mit Wetterdaten | 54.899 | 0 | Erhält Bestellungen ohne Wetterinformationen. |
| `LEFT JOIN` mit Restaurantdaten | 54.899 | 0 | Keine Zeilenverluste oder Vervielfachungen. |
| `LEFT JOIN` mit Städtedaten | 54.899 | 0 | Keine Zeilenverluste oder Vervielfachungen. |

**Verknüpfungsregeln:** Das Bestellstadtfeld wird über `restaurants.city` bestimmt, nicht über den Wohnort des Kunden. Wetterdaten werden über die Kombination aus Bestellstadt und Bestelldatum verknüpft. Marketingausgaben besitzen eine andere Granularität (Monat × Stadt × Kanal); sie werden getrennt aggregiert, damit Ausgaben nicht pro Bestellung mehrfach gezählt werden.

Die dokumentierte Fremdschlüsselprüfung Nr. 45 deckt nicht sämtliche Beziehungen der Tabelle `new_orders` ab. Diese Tabelle ist nicht Teil der sieben Tableau-Datenquellen.

## 6. Konsistenz der finanziellen Kennzahlen

Für Umsatzkennzahlen werden ausschließlich ausgelieferte Bestellungen (`status = 'delivered'`) berücksichtigt.

- **GMV / Bruttobestellwert:** Summe von `total_uah`.
- **AOV / durchschnittlicher Bestellwert:** GMV geteilt durch die Anzahl ausgelieferter Bestellungen.
- **Plattformumsatz:** `subtotal_uah * commission_rate + delivery_fee_uah - discount_clean`.
- **Summenprüfung:** `subtotal_uah - discount_clean + delivery_fee_uah` muss `total_uah` entsprechen.
- **Stornierungsquote:** stornierte Bestellungen geteilt durch alle bereinigten Bestellungen.
- **Verspätungsquote:** verspätete ausgelieferte Bestellungen geteilt durch alle ausgelieferten Bestellungen; verspätet bedeutet, dass die tatsächliche Lieferzeit die versprochene Lieferzeit überschreitet (Toleranz: 0 Minuten).

Nach Normalisierung der sechs negativen Rabatte meldet Audit Nr. 47 keine rechnerischen Abweichungen bei auswertbaren Summen. Der verwendete `COUNTIF` erfasst keine Vergleiche mit `NULL`-Ergebnis. Für Tableau ist das bereinigte Rabattfeld bzw. der bereits berechnete Plattformumsatz zu verwenden. Geldbeträge werden in UAH angegeben und für die Darstellung auf zwei Nachkommastellen gerundet.

### Kontrollwerte (SQL Nr. 47)

| Kennzahl | Ergebnis 2024–2025 |
| --- | ---: |
| Eindeutige Bestellungen | 54.899 |
| Ausgelieferte Bestellungen | 52.655 |
| Stornierte Bestellungen | 2.244 |
| Stornierungsquote | 4,09 % |
| GMV | 31.593.547,00 UAH |
| Durchschnittlicher Bestellwert | 600,01 UAH |
| Plattformumsatz | 6.687.663,71 UAH |
| Verspätete ausgelieferte Bestellungen | 15.199 |
| Verspätungsquote | 28,87 % |
| Kunden mit mindestens einer Bestellung (einschließlich Stornierungen) | 6.291 |
| Negative Rabatte im bereinigten Rabattfeld | 0 |
| Festgestellte rechnerische Abweichungen | 0 |

## 7. Datenbereitstellung für Tableau

| Datenquelle | Zeilen | Herkunft |
| --- | ---: | --- |
| Bereinigte Bestellungen | 54.899 | Geprüfter CSV-Export aus `vw_orders_clean` |
| Bereinigte Kunden | 7.000 | Lokale Reproduktion der Bereinigungsregeln aus SQL Nr. 39 |
| `restaurants` | 186 | Original-CSV |
| `couriers` | 375 | Original-CSV |
| `cities` | 5 | Original-CSV |
| `weather_daily` | 3.798 | Original-CSV |
| `marketing_spend` | 480 | Original-CSV |

Der Bestellexport enthält 27 Spalten und wurde laut Auditprotokoll schlüsselbasiert mit einer unabhängigen Reproduktion der Bereinigungsregeln aus den Original-CSV-Dateien verglichen. Die übrigen Felder stimmten je Bestell-ID innerhalb der dokumentierten numerischen Toleranz von 10⁻⁸ überein; Zeitstempel wurden für den Vergleich auf UTC normalisiert.

## 8. Einschränkungen und analytische Konsequenzen

- Fehlende Bewertungen können zu einer Selektionsverzerrung führen; die Bewertungsanalysen repräsentieren nur bewertete Bestellungen.
- Fehlende Wetterdaten begrenzen einzelne wetterbezogene Vergleiche, nicht den Gesamtumsatz.
- Die Granularität der Marketingdaten unterscheidet sich von Bestell- und Kundendaten. Vorläufige Prüfungen zeigten Lücken bei der Zuordnung nach Monat, Stadt und Kanal; diese dürfen nicht durch erfundene Ausgaben geschlossen werden. Der CAC bezieht sich gemäß Aufgabenstellung auf Neuregistrierungen im Analysezeitraum.
- Statistische Ausreißer sind nicht automatisch fehlerhaft. Plausible lange Lieferungen können reale operative Probleme widerspiegeln; ungültige Werte werden anhand der dokumentierten fachlichen Grenzen ausgeschlossen. Separate IQR-Ergebnisse befinden sich, soweit erfasst, im Google-Sheets-Arbeitsstand; hier werden keine unbestätigten Fallzahlen ergänzt.
- Die Original-CSV-Dateien wurden als maßgebliche Datenbasis verwendet. Eine vollständige wertweise Gegenüberstellung des ursprünglichen XLSX mit allen CSV-Dateien ist nicht dokumentiert. Ebenso bedeutet eine Schema- und Zeilenanzahlprüfung keine vollständige Wertgleichheit aller Rohdatentabellen in BigQuery.
- Die Daten umfassen zwei Jahre; langfristige Saisonalität und kausale Effekte können aus den beschreibenden Auswertungen allein nicht nachgewiesen werden. Statistische Tests und Lieferzeitprognosen wurden in den Python-Blöcken 4 und 5 ergänzt. Die Testannahmen und die Grenzen der Prognose sind bei der Interpretation zu berücksichtigen.

### Ergänzende Datenprüfungen in Python

- **Block 4 – EDA und statistische Tests:** Die Bereinigung orientiert sich an den SQL-Regeln. Die Verknüpfungen werden auf Kardinalität geprüft. Fachlich plausible Ausreißer werden nicht pauschal entfernt. Die Prüfung umfasst auch Verteilungen, Zusammenhänge und die Voraussetzungen der statistischen Tests. Im Checkout-A/B-Test erscheinen 5.293 Kunden in beiden Gruppen; die Unabhängigkeit der Sitzungen ist daher nicht gewährleistet. Die ergänzende kunden-geclusterte Auswertung beseitigt keine mögliche Kontamination durch wechselnde Testvarianten.
- **Block 5 – Machine Learning:** Chronologische Aufteilung in Training (bis 30.09.2025) und Test (01.10.–31.12.2025), zeitliche Kreuzvalidierung und Vorverarbeitung innerhalb der Pipeline. Die tatsächliche Zubereitungszeit wird als reguläres Prognosemerkmal ausgeschlossen, um Data Leakage zu vermeiden. Historisches Tageswetter dient als Proxy für Wetterprognosen; im operativen Einsatz müssen zum Prognosezeitpunkt verfügbare Wetterinformationen verwendet werden. Kuriermerkmale setzen eine bereits erfolgte Kurierzuordnung voraus.
- **Neue Bestellungen:** Die 300 Bestellungen in `new_orders` besitzen keine tatsächliche Lieferdauer. Die Prognosen werden getrennt von den Rohdaten gespeichert und dürfen nicht als realisierte Lieferkennzahlen interpretiert werden.

Die Python-Analysen sind in [Notebook 01](../notebooks/01_eda_tests.ipynb) und [Notebook 02](../notebooks/02_model.ipynb) dokumentiert. Die oben ausgewiesenen SQL-Kontrollwerte und Bereinigungsentscheidungen bleiben unverändert. Eine operative oder externe Validierung des Prognosemodells steht noch aus.

## 9. Prüfnachweise und weiterführende Dokumentation

| SQL-Nr. | Inhalt |
| --- | --- |
| 38 | Prüfung und Korrektur des Rabattvorzeichens |
| 39 | Bereinigte Views und Berechnungslogik |
| 40 | Vorhandensein der neun Tabellen und zwei Views |
| 41 | Zeilenanzahlen der Rohdatentabellen |
| 42 | Prüfung von 32 zentralen Feldnamen und Datentypen |
| 43 | Vollständiges Schema mit 76 Feldern |
| 44 | Eindeutigkeit und Vollständigkeit der Geschäftsschlüssel |
| 45 | Fremdschlüssel und Zuordnungen |
| 46 | JOIN-Integrität |
| 47 | Finale KPI-Kontrolle |

Die SQL-Abfragen und Ergebnis-CSV-Dateien sind in den Projektordnern [`sql`](../sql/) und [`results/csv`](../results/csv/) abgelegt. Weitere Quellen: [Datenwörterbuch](data_dictionary.md), [ER-Diagramm](er_diagram.png), Aufgabenbeschreibung der Akademie (S. 3–5, 9–13) und das Arbeitsprotokoll `sql_findings_working.md` (abschließende Einträge vom 24.11.2026). Frühere Zwischenberichte dienen nur als Arbeitsnachweise; für die endgültigen Kontrollzahlen ist der Abschluss des Audits Nr. 47 maßgeblich.

**Fazit:** Die dokumentierten SQL-Prüfungen sind abgeschlossen. Der bereinigte Bestellbestand und die zentralen finanziellen Kennzahlen stimmen mit den dokumentierten Kontrollwerten überein. Die sieben CSV-Datenquellen sind für die Tableau-Analyse vorbereitet. Die ergänzenden Python-Blöcke 4 und 5 sind abgeschlossen. Die oben beschriebenen Einschränkungen bleiben transparent und sind bei der Interpretation zu beachten.
