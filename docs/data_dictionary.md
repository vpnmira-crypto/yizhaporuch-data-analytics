# Datenwörterbuch – YizhaPoruch (ЇжаПоруч)

Deutsche Tech Akademie · Abschlussprojekt Datenanalyse

## 1. Datenbasis und Konventionen

- Fiktiver Essenslieferdienst in fünf ukrainischen Städten.
- Hauptanalysezeitraum: 01.01.2024–31.12.2025; ergänzende Daten zu Registrierungen ab Juni 2023, Wetter bis 31.01.2026 sowie neuen Bestellungen aus Januar 2026.
- BigQuery-Projekt: `yizhaporuch-final-project`, Dataset: `yizha_poruch` (EU).
- Alle Geldbeträge in ukrainischen Hrywnja (UAH).
- Datentypen entsprechen der dokumentierten BigQuery-Rohdatenschema-Prüfung. Spaltennamen bleiben unverändert.
- Die Beispieldaten sind illustrative, typgerechte Werte und keine verifizierten Originaldatensätze. Dezimalzahlen sind in deutscher Schreibweise dargestellt.
- PK = fachlicher Primärschlüssel; FK = fachlicher Fremdschlüssel. Die Markierung beschreibt das logische Modell, nicht physisch erzwungene Constraints. In der Rohdatenschicht sind Duplikate und NULL-Werte möglich; laut Audit sind alle 76 Spalten als nullable definiert.

## 2. Tabellenübersicht

| Tabelle | Inhalt | Rohdaten (Zeilen) | Spalten | Primärschlüssel |
|---|---|---:|---:|---|
| `orders` | Bestellungen | 55.078 | 21 | `order_id` |
| `customers` | Kunden | 7.025 | 8 | `customer_id` |
| `restaurants` | Partnerrestaurants | 186 | 8 | `restaurant_id` |
| `couriers` | Kuriere | 375 | 6 | `courier_id` |
| `cities` | Städte | 5 | 6 | `city` |
| `weather_daily` | Tageswetter | 3.798 | 5 | `date`, `city` |
| `marketing_spend` | Marketingausgaben | 480 | 4 | `month`, `city`, `channel` |
| `ab_test_sessions` | A/B-Test des Checkouts | 32.000 | 9 | `session_id` |
| `new_orders` | Neue Bestellungen für Prognosen | 300 | 9 | `order_id` |

## 3. Spaltenbeschreibungen

### 3.1 `orders` – Bestellungen

**Granularität:** Eine Zeile je Bestellung (fachlich; Rohdaten enthalten Duplikate).

| Spalte | BigQuery-Typ | Schlüssel | Beschreibung | Beispiel |
|---|---|---|---|---|
| `order_id` | `STRING` | PK | Eindeutige Bestell-ID (fachlicher Primärschlüssel). | `O0001` |
| `customer_id` | `STRING` | FK → `customers.customer_id` | ID des bestellenden Kunden. | `C0001` |
| `restaurant_id` | `STRING` | FK → `restaurants.restaurant_id` | ID des Partnerrestaurants. | `R0026` |
| `courier_id` | `STRING` | FK → `couriers.courier_id` | ID des zugeordneten Kuriers; bei Stornierungen ggf. leer. | `K0001` |
| `order_datetime` | `TIMESTAMP` | – | Zeitpunkt der Bestellung. | `2025-12-01 18:30:00 UTC` |
| `platform` | `STRING` | – | Bestellplattform: ios, android oder web. | `ios` |
| `payment_method` | `STRING` | – | Zahlungsmethode; in Rohdaten unterschiedliche Schreibweisen. | `card` |
| `items_count` | `INT64` | – | Anzahl der bestellten Artikel. | `3` |
| `subtotal_uah` | `FLOAT64` | – | Warenwert vor Rabatt, ohne Liefergebühr (UAH). | `600,00` |
| `discount_uah` | `FLOAT64` | – | Rabattbetrag (UAH); negative Rohwerte werden in der Analyse korrigiert. | `50,00` |
| `delivery_fee_uah` | `FLOAT64` | – | Liefergebühr (UAH). | `40,00` |
| `total_uah` | `FLOAT64` | – | Vom Kunden gezahlter Gesamtbetrag gemäß Warenwert minus Rabatt plus Liefergebühr (UAH). | `590,00` |
| `tip_uah` | `INT64` | – | Trinkgeld für den Kurier (UAH). | `20` |
| `promo_code` | `STRING` | – | Gutscheincode; NULL bei Bestellungen ohne Code. | `WELCOME20` |
| `distance_km` | `FLOAT64` | – | Entfernung zwischen Restaurant und Kunde (km). | `3,5` |
| `status` | `STRING` | – | Bestellstatus: delivered oder cancelled. | `delivered` |
| `cancel_reason` | `STRING` | – | Stornierungsgrund; bei ausgelieferten Bestellungen nicht erforderlich. | `long_wait` |
| `prep_time_min` | `FLOAT64` | – | Tatsächliche Zubereitungsdauer (Min.). | `15,0` |
| `promised_time_min` | `FLOAT64` | – | Vom Service zugesagte Lieferzeit (Min.). | `40,0` |
| `delivery_time_min` | `FLOAT64` | – | Tatsächliche Dauer von Bestellung bis Lieferung (Min.). | `45,0` |
| `customer_rating` | `FLOAT64` | – | Optionale Kundenbewertung auf einer Skala von 1 bis 5. | `4` |

### 3.2 `customers` – Kunden

**Granularität:** Eine Zeile je registriertem Kunden (fachlich; Rohdaten enthalten Duplikate).

| Spalte | BigQuery-Typ | Schlüssel | Beschreibung | Beispiel |
|---|---|---|---|---|
| `customer_id` | `STRING` | PK | Eindeutige Kunden-ID (fachlicher Primärschlüssel). | `C0001` |
| `signup_date` | `DATE` | – | Registrierungsdatum des Kunden; Daten ab Juni 2023. | `2024-06-15` |
| `city` | `STRING` | FK → `cities.city` | Wohn- bzw. Kundenstadt gemäß Datensatz; nicht automatisch der Bestellort. | `Kyiv` |
| `age` | `FLOAT64` | – | Alter des Kunden in Jahren; fehlende oder unplausible Werte möglich. | `29` |
| `gender` | `STRING` | – | Geschlecht gemäß Datensatz: F oder M; fehlende Werte möglich. | `F` |
| `acquisition_channel` | `STRING` | – | Akquisitionskanal: organic, google_ads, instagram, tiktok oder referral. | `referral` |
| `device_os` | `STRING` | – | Primäres Gerätebetriebssystem bzw. Geräteplattform. | `android` |
| `loyalty_member` | `INT64` | – | Teilnahme am Treueprogramm: 1 = ja, 0 = nein. | `1` |

### 3.3 `restaurants` – Partnerrestaurants

**Granularität:** Eine Zeile je Partnerrestaurant.

| Spalte | BigQuery-Typ | Schlüssel | Beschreibung | Beispiel |
|---|---|---|---|---|
| `restaurant_id` | `STRING` | PK | Eindeutige Restaurant-ID. | `R0026` |
| `restaurant_name` | `STRING` | – | Name des Partnerrestaurants. | `Big Patty` |
| `city` | `STRING` | FK → `cities.city` | Standort des Restaurants; bestimmt die Bestellstadt. | `Kyiv` |
| `cuisine` | `STRING` | – | Küchenart des Restaurants. | `Pizza` |
| `price_level` | `INT64` | – | Preisniveau des Restaurants auf einer Skala von 1 bis 3. | `2` |
| `avg_prep_time_min` | `FLOAT64` | – | Vom Restaurant angegebene durchschnittliche Zubereitungszeit (Min.). | `15,0` |
| `commission_rate` | `FLOAT64` | – | Provisionssatz als Anteil des Warenwerts; 0,20 entspricht 20 %. | `0,20` |
| `partner_since` | `DATE` | – | Datum des Beginns der Partnerschaft. | `2023-08-01` |

### 3.4 `couriers` – Kuriere

**Granularität:** Eine Zeile je Kurier.

| Spalte | BigQuery-Typ | Schlüssel | Beschreibung | Beispiel |
|---|---|---|---|---|
| `courier_id` | `STRING` | PK | Eindeutige Kurier-ID. | `K0001` |
| `city` | `STRING` | FK → `cities.city` | Dem Kurier zugeordnete Stadt. | `Lviv` |
| `vehicle_type` | `STRING` | – | Verkehrsmittel: bike, scooter oder car. | `bike` |
| `employment_type` | `STRING` | – | Beschäftigungsart: full-time oder part-time. | `full-time` |
| `hire_date` | `DATE` | – | Einstellungsdatum des Kuriers. | `2024-03-01` |
| `courier_age` | `INT64` | – | Alter des Kuriers in Jahren. | `30` |

### 3.5 `cities` – Städte

**Granularität:** Eine Zeile je Stadt im Liefergebiet.

| Spalte | BigQuery-Typ | Schlüssel | Beschreibung | Beispiel |
|---|---|---|---|---|
| `city` | `STRING` | PK | Eindeutiger Stadtname im Referenzverzeichnis. | `Kyiv` |
| `region` | `STRING` | – | Region der Stadt. | `Kyiv` |
| `latitude` | `FLOAT64` | – | Geografischer Breitengrad in Dezimalgrad. | `50,45` |
| `longitude` | `FLOAT64` | – | Geografischer Längengrad in Dezimalgrad. | `30,52` |
| `population_k` | `INT64` | – | Einwohnerzahl in Tausend. | `1000` |
| `launch_date` | `DATE` | – | Datum des Service-Starts in der Stadt. | `2023-06-01` |

### 3.6 `weather_daily` – Tageswetter

**Granularität:** Eine Zeile je Stadt und Kalendertag; zusammengesetzter Schlüssel.

| Spalte | BigQuery-Typ | Schlüssel | Beschreibung | Beispiel |
|---|---|---|---|---|
| `date` | `DATE` | PK | Kalendertag der Wetterbeobachtung. | `2025-12-01` |
| `city` | `STRING` | PK / FK → `cities.city` | Stadt der Wetterbeobachtung. | `Lviv` |
| `condition` | `STRING` | – | Wetterlage: clear, cloudy, rain oder snow. | `snow` |
| `temp_c` | `FLOAT64` | – | Durchschnittliche Tagestemperatur in Grad Celsius. | `-2,5` |
| `precipitation_mm` | `FLOAT64` | – | Niederschlagsmenge (mm). | `3,0` |

### 3.7 `marketing_spend` – Marketingausgaben

**Granularität:** Eine Zeile je Monat, Stadt und Akquisitionskanal; zusammengesetzter Schlüssel.

| Spalte | BigQuery-Typ | Schlüssel | Beschreibung | Beispiel |
|---|---|---|---|---|
| `month` | `DATE` | PK | Erster Kalendertag des Abrechnungsmonats. | `2025-01-01` |
| `city` | `STRING` | PK / FK → `cities.city` | Stadt, der die Marketingausgaben zugeordnet sind. | `Kyiv` |
| `channel` | `STRING` | PK | Marketing- bzw. Akquisitionskanal. | `google_ads` |
| `spend_uah` | `FLOAT64` | – | Marketingausgaben (UAH); bei referral Empfehlungsprämien. Für organic sind keine Ausgaben erfasst. | `1200,00` |

### 3.8 `ab_test_sessions` – A/B-Test des Checkouts

**Granularität:** Eine Zeile je Sitzung, in der der Checkout erreicht wurde.

| Spalte | BigQuery-Typ | Schlüssel | Beschreibung | Beispiel |
|---|---|---|---|---|
| `session_id` | `STRING` | PK | Eindeutige Sitzungs-ID. | `S0001` |
| `customer_id` | `STRING` | FK → `customers.customer_id` | ID des Kunden, dem die Sitzung zugeordnet ist. | `C0001` |
| `session_datetime` | `TIMESTAMP` | – | Zeitpunkt der Checkout-Sitzung. | `2025-11-01 14:15:00 UTC` |
| `test_group` | `STRING` | – | Testgruppe: control (alter Checkout) oder treatment (neuer Checkout). | `treatment` |
| `device_os` | `STRING` | – | Gerätebetriebssystem bzw. Plattform der Sitzung. | `ios` |
| `city` | `STRING` | FK → `cities.city` | Der Sitzung zugeordnete Stadt. | `Odesa` |
| `checkout_time_sec` | `FLOAT64` | – | Verweildauer im Checkout (Sek.). | `30,0` |
| `converted` | `INT64` | – | Konversionsindikator: 1 = Bestellung, 0 = keine Bestellung. | `1` |
| `order_value_uah` | `FLOAT64` | – | Bestellwert (UAH), nur bei converted = 1 vorhanden. | `590,00` |

### 3.9 `new_orders` – Neue Bestellungen für Prognosen

**Granularität:** Eine Zeile je neuer Bestellung aus Januar 2026; ohne tatsächliche Lieferdauer.

| Spalte | BigQuery-Typ | Schlüssel | Beschreibung | Beispiel |
|---|---|---|---|---|
| `order_id` | `STRING` | PK | Eindeutige ID der neuen Bestellung. | `O60001` |
| `customer_id` | `STRING` | FK → `customers.customer_id` | ID des bestellenden Kunden. | `C0001` |
| `restaurant_id` | `STRING` | FK → `restaurants.restaurant_id` | ID des Partnerrestaurants. | `R0026` |
| `courier_id` | `STRING` | FK → `couriers.courier_id` | ID des zugeordneten Kuriers. | `K0001` |
| `order_datetime` | `TIMESTAMP` | – | Zeitpunkt der neuen Bestellung. | `2026-01-10 12:00:00 UTC` |
| `platform` | `STRING` | – | Bestellplattform: ios, android oder web. | `web` |
| `items_count` | `INT64` | – | Anzahl der bestellten Artikel. | `2` |
| `distance_km` | `FLOAT64` | – | Entfernung zwischen Restaurant und Kunde (km). | `4,2` |
| `promised_time_min` | `FLOAT64` | – | Vom Service zugesagte Lieferzeit (Min.). | `45,0` |

## 4. Beziehungen und Analyseebene

Das vollständige logische Modell ist in der [ER-Diagramm-Datei](er_diagram.png) und in der [DBML-Quelldatei](er_diagram.dbml) dokumentiert.

- Bestellungen und neue Bestellungen referenzieren Kunden, Restaurants und Kuriere. Checkout-Sitzungen referenzieren Kunden.
- Die Stadtentabelle ist die Referenz für die Stadtfelder der Stammdaten, Wetterdaten, Marketingausgaben und Checkout-Sitzungen.
- Die **Bestellstadt** wird über `orders.restaurant_id → restaurants.restaurant_id → restaurants.city` ermittelt; sie ist nicht zwingend identisch mit der Kundenstadt.
- Wetterdaten werden logisch über `restaurants.city = weather_daily.city` und `DATE(orders.order_datetime) = weather_daily.date` verbunden. Die Zuordnung ist kein direkter Fremdschlüssel in `orders`.
- Für allgemeine Bestell-KPI müssen Bestellungen ohne Wetter- oder Kurierzuordnung erhalten bleiben (LEFT JOIN). Marketingausgaben dürfen wegen der unterschiedlichen Granularität nicht nach einem direkten JOIN auf Bestellebene summiert werden.

## 5. Bereinigte Analysedaten

| Objekt | Zeilen | Beschreibung |
|---|---:|---|
| `vw_orders_clean` | 54.899 | Bereinigte Bestellungen; 52.655 ausgeliefert, 2.244 storniert. |
| `vw_customers_clean` | 7.000 | Eindeutige Kunden mit normalisierten Städten, bereinigtem Alter und ergänzter Kategorie für fehlendes Geschlecht. |

Die Rohdaten bleiben unverändert. Für Tableau wurden die Bestellungen aus der geprüften View exportiert; die bereinigten Kunden wurden laut Audit lokal nach denselben Bereinigungsregeln reproduziert. Weitere fünf Tableau-Quellen stammen aus dem ursprünglichen CSV-Archiv.

### Dokumentierte abgeleitete Felder (Auswahl)

| Feld | Bedeutung / Berechnungsregel |
|---|---|
| `order_date` | Kalendertag der Bestellung aus `order_datetime`. |
| `city` | Bestellstadt aus dem Partnerrestaurant (bei bereinigten Bestellungen). |
| `payment_clean` | Normalisierte Zahlungsmethode (Kleinbuchstaben, Rand-Leerzeichen entfernt). |
| `discount_clean` | Normalisierter Rabattbetrag: `ABS(discount_uah)`. |
| `platform_revenue` | Plattformumsatz bei ausgelieferten Bestellungen: Warenwert × Provision + Liefergebühr − normalisierter Rabatt; sonst NULL. |
| `is_late` | 1 bei tatsächlicher Lieferdauer über der zugesagten Zeit, sonst 0 für ausgelieferte Bestellungen; bei Stornierungen NULL. |

Diese Auswahl beschreibt fachlich dokumentierte Ableitungen, nicht das vollständige physische Schema der Views. Die Tabelle `new_orders` bleibt als unveränderter Quelldatenbestand dokumentiert. Ihre 300 Bestellungen werden in [Python-Notebook 02](../notebooks/02_model.ipynb) für die Lieferzeitprognose verwendet. Prognostizierte Lieferzeiten und Lieferstatus sind abgeleitete Modellergebnisse, keine Felder der ursprünglichen Tabelle und keine beobachteten Lieferzeiten. Die Prognosen werden separat in [`predictions.csv`](../notebooks/predictions.csv) gespeichert.

## 6. Quellen und Prüfstand

- Deutsche Tech Akademie: *Фінальний проєкт: аналітика сервісу доставки їжі*, S. 2–5 (Datenbasis und Metriken), S. 13–14 (Tableau-Felder).
- Projekt-Checkliste, Abschnitt 1 (Datenwörterbuch mit Spaltenname, Typ, Beschreibung und Beispiel).
- `er_diagram.dbml` und `er_diagram.png`: logisches Modell.
- SQL-Audit Nr. 41–47, dokumentiert im Arbeitsjournal vom 24.11.2026: neun Rohdatentabellen, 76 Spalten, Zeilenzahlen, Schlüssel und Kontroll-KPI. Die Übereinstimmung der Spaltennamen und Zeilenzahlen mit den ursprünglichen CSV-Dateien ist dort dokumentiert. Eine vollständige XLSX-Zellwertprüfung wurde nicht durchgeführt.
