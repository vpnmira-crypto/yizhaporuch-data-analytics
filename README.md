# YizhaPoruch (ЇжаПоруч) – Geschäftsanalyse eines Essenslieferdienstes

**Abschlussprojekt Data Analytics · Deutsche Tech Akademie**  
**Analysezeitraum:** 01.01.2024–31.12.2025  
**Tools:** Google Sheets · Google BigQuery (GoogleSQL) · Tableau · Python (Jupyter Notebook)

## 1. Projektziel

YizhaPoruch ist ein fiktiver Essenslieferdienst, der Kunden, Restaurants und Kuriere in fünf ukrainischen Städten verbindet. Ziel des Projekts ist es, die Geschäftsentwicklung, die Lieferqualität, die Kundenbindung, die Marketingeffizienz und einen neuen Checkout anhand der bereitgestellten Daten zu untersuchen, ein Modell zur Lieferzeitprognose zu entwickeln und daraus konkrete Handlungsempfehlungen abzuleiten.

Die Ergebnisse richten sich an die Geschäftsführung, das operative Management, das Marketing und das Produktteam. Die Untersuchung verbindet nachvollziehbare SQL-Analysen und interaktive Tableau-Dashboards mit explorativer Datenanalyse, statistischen Tests und Machine Learning in Python.

## 2. Zentrale Kennzahlen

| Kennzahl | 2024–2025 |
|---|---:|
| Bestellungen (bereinigt) | 54.899 |
| Ausgelieferte Bestellungen | 52.655 |
| Stornierte Bestellungen | 2.244 |
| Bruttobestellwert (GMV) | 31.593.547,00 UAH |
| Plattformumsatz | 6.687.663,71 UAH |
| Durchschnittlicher Bestellwert (AOV) | 600,01 UAH |
| Stornierungsquote | 4,09 % |
| Verspätungsquote | 28,87 % |
| Kunden (bereinigter Bestand) | 7.000 |
| Kunden mit mindestens einer Bestellung (inkl. Stornierungen) | 6.291 |
| Partnerrestaurants | 186 |
| Kuriere | 375 |
| Städte | 5 |

**Quelle:** SQL Nr. 47 (finale KPI-Kontrolle); bereinigter Kundenbestand gemäß SQL-Audit und Nr. 35. Alle Geldbeträge sind in ukrainischen Hrywnja (UAH) angegeben. GMV, AOV und Plattformumsatz beziehen sich ausschließlich auf ausgelieferte Bestellungen. Der Plattformumsatz ist kein Gewinn.

## 3. Zentrale Geschäftsfragen und Antworten

| Nr. | Geschäftsfrage | Ergebnis | Nachweis |
|---:|---|---|---|
| 1 | Wie entwickeln sich Bestellungen, Umsatz und Bestellwert? Gibt es saisonale Muster? | 2025 steigt der GMV um **60,82 %** bei 61,03 % mehr ausgelieferten Bestellungen und nahezu unverändertem AOV (−0,13 %); in beiden Jahren liegt der GMV-Höchstwert im Dezember. | Nr. 31 |
| 2 | Welche Städte, Küchenarten und Restaurants bringen den höchsten Umsatz? | Kyiv erzielt **40,89 %** des Plattformumsatzes (2.734.540,88 UAH); Pizza führt die Küchenarten mit 1.503.062,00 UAH an, Big Patty die Restaurants mit 162.862,58 UAH. | Nr. 32 |
| 3 | Welche Faktoren stehen mit Lieferzeit und Verspätungen in Zusammenhang? | Bei Fahrradlieferungen im Schnee sind **71,78 %** verspätet (Ø 48,69 Min.); ab 6 km beträgt die durchschnittliche Lieferzeit 53,84 Min. | Nr. 33 |
| 4 | Wie hängen Verspätungen und Wetter mit Bewertungen und Stornierungen zusammen? | Pünktliche Lieferungen erhalten Ø **4,51** Bewertungspunkte, verspätete 3,35 und Lieferungen mit über 20 Min. Verspätung 2,56; bei Schnee beträgt die Stornierungsquote 6,50 % gegenüber 3,96 % bei klarem Wetter. | Nr. 34 |
| 5 | Welche Akquisitionskanäle bringen wertvolle Kunden, und wie hoch ist der CAC? | Referral erzielt **1.551,38 UAH** Plattformumsatz je Neukunde bei 100,00 UAH CAC; TikTok liegt mit 364,84 UAH unter seinem CAC von 413,77 UAH. | Nr. 35, ergänzend Nr. 28 |
| 6 | Erhöhen Gutscheincodes den Bestellwert und die Wiederbestellungen? | FRIDAY15 weist einen um **6,39 %** höheren Warenwert vor Rabatt als Bestellungen ohne Gutschein auf, aber einen niedrigeren AOV; nach WELCOME20 bestellen 71,43 % der betrachteten Kunden erneut (inkl. späterer Stornierungen). | Nr. 36, ergänzend Nr. 29 und 30 |
| 7 | Soll der neue Checkout für alle Nutzer eingeführt werden? | Die beobachtete Konversion steigt von 11,20 % auf **12,42 %** (+1,22 Prozentpunkte), die mediane Checkout-Dauer sinkt von 83 auf 70 Sekunden; der Python-Test ergibt einen p-Wert von 0,000771. Wegen der Überschneidung der Testgruppen ist eine weitere Prüfung vor dem vollständigen Rollout erforderlich. | SQL Nr. 37, Python Notebook 01 |
| 8 | Wie lässt sich die Lieferzeit genauer vorhersagen? | XGBoost erreicht einen MAE von **4,18 Min.** gegenüber 8,53 Min. bei der bisherigen Formel; die Reduktion beträgt 50,97 %. Das Modell ist noch nicht im operativen Einsatz. | Python Notebook 02 |

Ausführliche SQL-Ergebnisse, Segmentvergleiche, Quellen und Interpretationsgrenzen: [Geschäftsergebnisse und Handlungsempfehlungen](docs/business_findings.md). Die zugehörigen SQL-Abfragen liegen im Ordner [`sql/`](sql/), die Ergebnisexporte in [`results/csv/`](results/csv/).

## 4. Datenbasis und Datenqualität

Die Akademie stellt neun Tabellen mit historischen Bestellungen, Kunden, Partnerrestaurants, Kurieren, Städten, Wetterdaten, Marketingausgaben, Checkout-Testdaten und neuen Bestellungen bereit.

| Tabelle | Rohdaten (Zeilen) | Inhalt |
|---|---:|---|
| `orders` | 55.078 | Bestellungen |
| `customers` | 7.025 | Kunden |
| `restaurants` | 186 | Partnerrestaurants |
| `couriers` | 375 | Kuriere |
| `cities` | 5 | Städte |
| `weather_daily` | 3.798 | Tageswetter |
| `marketing_spend` | 480 | Marketingausgaben |
| `ab_test_sessions` | 32.000 | Checkout-A/B-Test |
| `new_orders` | 300 | Neue Bestellungen für Prognosen |

Die Hauptanalyse umfasst die Jahre 2024 und 2025. Ergänzende Daten enthalten Kundenregistrierungen ab Juni 2023, Wetterdaten bis Januar 2026 und neue Bestellungen aus Januar 2026.

### Datenmodell

![ER-Diagramm mit neun Tabellen und ihren logischen Beziehungen](docs/er_diagram.png)

- [Datenwörterbuch – 76 Felder](docs/data_dictionary.md)
- [DBML-Quelldatei](docs/er_diagram.dbml)
- [Datenqualität und Datenbereinigung](docs/data_quality.md)

### Wesentliche Bereinigungsentscheidungen

| Problem | Betroffene Zeilen | Maßnahme |
|---|---:|---|
| Doppelte Bestell-IDs | 140 | Überzählige Duplikate entfernen |
| Doppelte Kunden-IDs | 25 | Überzählige Duplikate entfernen |
| Ungültige Entfernungen | 20 | Nach Deduplizierung ausschließen |
| Ungültige Lieferzeiten | 19 | Nach Deduplizierung ausschließen; fachlich zulässige NULL-Werte erhalten |
| Unplausible Altersangaben | 6 (Rohdaten) | Auf NULL setzen |
| Abweichende Schreibweisen der Kundenstädte | 212 (Rohdaten) | Städtenamen standardisieren |
| Negative Rabatte / rechnerische Abweichungen | 6 (dieselben Bestellungen) | Rabattvorzeichen mit `ABS()` normalisieren |
| Fehlende Kurierzuordnung | 344 | Stornierte Bestellungen erhalten |
| Fehlende Wetterzuordnung | 163 (bereinigt) | Bestellungen für allgemeine KPI erhalten; bei Wetteranalysen separat behandeln |
| Fehlende Kundenbewertungen | 31.361 (bereinigt) | Keine künstlichen Bewertungen ergänzen |

Die SQL-Bereinigung reduziert den Bestellbestand von 55.078 auf 54.899 Zeilen und den Kundenbestand von 7.025 auf 7.000. Die Rohdaten bleiben erhalten. Die Fallzahlen unterschiedlicher Prüfungen dürfen nicht pauschal addiert werden.

## 5. Vorgehen und Werkzeuge

### Google Sheets – Datenvorbereitung und erste Analysen

- Bearbeitung der Aufgaben 1.1–1.14: Datenbereinigung, Änderungsprotokoll, IQR-Ausreißerprüfung, berechnete Spalten, Pivot-Tabellen, Diagramme und Hypothesen.
- Export der bereinigten Bestell- und Kundendaten als CSV.
- Die endgültigen Kennzahlen dieses README basieren auf dem geprüften SQL-Bestand, nicht auf einer Vermischung der beiden Bereinigungswege.

### Google BigQuery – SQL-Analyse

- Projekt `yizhaporuch-final-project`, Dataset `yizha_poruch` (EU, Sandbox).
- 47 SQL-Abfragen für Datenqualität, Aggregationen, JOINs, CTEs, Fensterfunktionen, Geschäftsfragen und abschließende Prüfungen.
- Bereinigte Views `vw_orders_clean` und `vw_customers_clean`.
- Verwendung von `GROUP BY`, `HAVING`, `ROW_NUMBER`, `RANK`, `LAG`, `LEAD` und kumulierten Summen.
- Finale Audits Nr. 40–47: Tabellenbestand, Zeilenzahlen, Datentypen, Schlüssel, JOIN-Integrität und KPI-Kontrolle.

**Beispiel für die Relevanz der JOIN-Integrität:** Ein INNER JOIN der bereinigten Bestellungen mit den rohen Kundendaten erzeugt 195 zusätzliche Zeilen; der JOIN mit den bereinigten Kundendaten erhält alle 54.899 Bestellungen ohne Vervielfachung. Ein INNER JOIN mit den Wetterdaten würde 163 Bestellungen ausschließen. Für allgemeine Geschäftskennzahlen werden deshalb geeignete LEFT JOINs eingesetzt.

### Tableau – Interaktive Visualisierung

Die Arbeitsmappe `YizhaPoruch_Final_Project.twbx` verwendet sieben CSV-Datenquellen und enthält drei Dashboards sowie eine Story mit sieben Story-Punkten.

| Dashboard | Inhalt |
|---|---|
| **Geschäftsüberblick** | KPI und Jahresvergleich, monatlicher GMV, Städtekarte, Top-N-Restaurants nach GMV, Plattformumsatz nach Küchenart |
| **Lieferung** | Verspätungen nach Wochentag und Stunde, Wetter und Verkehrsmittel, Kundenbewertungen, Lieferzeit nach Distanzgruppen |
| **Kunden und Marketing** | Akquisitionskanäle und CAC, neue und wiederkehrende Kunden, Bestellhäufigkeit, Gutscheincodes |
| **Story** | Sieben Story-Punkte mit zentralen Ergebnissen und Handlungsempfehlungen |

Die Dashboards unterstützen interaktive Filter, Dashboard-Aktionen, berechnete Felder, LOD-Ausdrücke und Parameter (Top N sowie tolerierte Verspätung). Bei der Interpretation sind Filtereinstellungen, Betrachtungszeitraum und Verspätungstoleranz zu beachten. Die Standard-Verspätungsquote verwendet eine Toleranz von 0 Minuten.

Die deskriptive A/B-Test-Auswertung basiert auf SQL Nr. 37; die Checkout-Sitzungen gehören nicht zu den sieben regulären Tableau-Datenquellen.

### Python – Explorative Datenanalyse und statistische Tests (Block 4)

Alle 17 Aufgaben des Blocks 4 wurden bearbeitet. Die deskriptive SQL-Auswertung des Checkout-Tests wurde in Python durch statistische Analysen ergänzt. Die Arbeit ist im Notebook [`01_eda_tests.ipynb`](notebooks/01_eda_tests.ipynb) dokumentiert.

| Kennzahl | Ergebnis |
|---|---:|
| Anzahl der Sitzungen | 32.000 |
| Konversion (Kontrollgruppe → Testgruppe) | 11,20 % → 12,42 % |
| Veränderung der Konversion | +1,22 Prozentpunkte |
| p-Wert des Konversionstests | 0,000771 |
| Veränderung der medianen Checkout-Dauer | −13 Sek. |
| Durchschnittlicher Bestellwert (AOV) | Kein statistisch signifikanter Unterschied festgestellt |
| Kunden in beiden Testgruppen | 5.293 |

Rechnerisch entspricht die beobachtete Differenz rund 390 zusätzlichen Bestellungen, wenn 32.000 Sitzungen vollständig auf den neuen Checkout umgestellt würden und die beobachtete Konversionsdifferenz bestehen bliebe. Es handelt sich um eine Szenariorechnung, nicht um tatsächlich erzielte zusätzliche Bestellungen.

Der p-Wert liegt unter dem üblichen Signifikanzniveau von 5 %. Allerdings waren 5.293 Kunden in beiden Gruppen vertreten. Die Unabhängigkeit der Beobachtungen ist daher nicht gewährleistet. Das Ergebnis ist ein Hinweis auf eine Verbesserung, aber kein abschließender kausaler Nachweis. Vor einem vollständigen Rollout sollte ein Test mit konsistenter Gruppenzuweisung auf Kundenebene oder eine Auswertung, die wiederholte Beobachtungen berücksichtigt, erfolgen.

### Python – Machine Learning und Lieferzeitprognose (Block 5)

Alle 14 Aufgaben des Blocks 5 wurden bearbeitet. Ziel war es, die Lieferzeitprognose zu verbessern und das leistungsstärkste untersuchte Modell auf 300 neue Bestellungen anzuwenden. Der Modellvergleich und die Prognosen sind im Notebook [`02_model.ipynb`](notebooks/02_model.ipynb) dokumentiert.

| Kennzahl | Ergebnis |
|---|---:|
| MAE der bisherigen Formel | 8,53 Min. |
| MAE von XGBoost | 4,18 Min. |
| Reduktion des MAE | 50,97 % |
| R² von XGBoost | 0,7923 |

Der MAE (Mean Absolute Error) beschreibt die durchschnittliche absolute Abweichung zwischen tatsächlicher und prognostizierter Lieferzeit. XGBoost weist im durchgeführten Modellvergleich den geringsten MAE auf. Die prozentuale Verbesserung ist der ausgewiesene Wert des Modellvergleichs; die MAE-Werte in der Tabelle sind gerundet.

**Prognosen für 300 neue Bestellungen:**

| Prognostizierter Lieferstatus | Anzahl |
|---|---:|
| Pünktlich | 213 |
| Verspätet | 87 |
| Gesamt | 300 |

Die vorhergesagten Lieferstatus sind keine beobachteten Lieferergebnisse. Das Modell wurde noch nicht im operativen Betrieb eingesetzt.

Die Notebooks, die CSV-Exporte der statistischen Tests, des Modellvergleichs und der Prognosen sowie die Datei [`requirements.txt`](notebooks/requirements.txt) mit Bibliotheksversionen befinden sich im Ordner [`notebooks/`](notebooks/).

## 6. Handlungsempfehlungen

| Priorität | Maßnahme | Grundlage und Erfolgsmessung |
|---:|---|---|
| 1 | Lieferqualität verbessern: Kapazitäten in Spitzenstunden, wetterabhängige Disposition und Kurier-Einarbeitung testen. | 28,87 % verspätete Lieferungen insgesamt; 71,78 % bei Fahrrad und Schnee. Verspätungsquote, Lieferzeit und Kosten überwachen. |
| 2 | Kunden frühzeitig über drohende Verspätungen informieren und Eskalationsprozesse testen. | Ø Bewertung 2,56 bei mehr als 20 Min. Verspätung; 653 Stornierungen wegen langer Wartezeit. Bewertungen und lange Verspätungen beobachten. |
| 3 | Referral in kontrollierten Budgettests ausbauen, TikTok optimieren und Gutscheine gezielt evaluieren. | Plattformumsatz/CAC: 15,51 bei Referral und 0,88 bei TikTok; Kohortenwert, CAC, Deckungsbeitrag und Wiederbestellungen beobachten. |
| 4 | Den neuen Checkout mit konsistenter Gruppenzuweisung erneut prüfen, danach gegebenenfalls stufenweise ausrollen. | +1,22 Prozentpunkte beobachtete Konversion; −13 Sek. mediane Checkout-Dauer. Die Überschneidung der Testgruppen berücksichtigen; Konversion, AOV und technische Stabilität absichern. |
| 5 | Wachstumskapazitäten zum Jahresende planen und wichtige Restaurantpartnerschaften sichern. | +60,82 % GMV im Jahr 2025; Kyiv trägt 40,89 % zum Plattformumsatz bei. Umsatz und Servicequalität gemeinsam verfolgen. |
| 6 | XGBoost zunächst in einem operativen Pilotprojekt erproben. | MAE von 4,18 statt 8,53 Min. Prognosefehler, Verspätungsquote und Modellstabilität anhand neuer realisierter Lieferungen prüfen. |

Die Priorisierung ist ein analytischer Vorschlag; die erwartete Wirkung der Maßnahmen wurde nicht experimentell nachgewiesen.

## 7. Einschränkungen und nächste Schritte

- Zwei Beobachtungsjahre liefern Hinweise auf saisonale Muster, aber keinen Nachweis langfristig stabiler Saisonalität.
- Fehlende freiwillige Bewertungen können die Bewertungsanalysen verzerren. Wettervergleiche basieren auf Bestellungen mit verfügbarer Wetterzuordnung.
- Die Gruppenvergleiche zeigen Zusammenhänge; sie belegen keine Kausalität.
- Marketingkennzahlen beruhen auf erfassten Ausgaben und Registrierungskohorten. Unterschiedliche Beobachtungsdauern, Zuordnungslücken und fehlende operative Kosten begrenzen die Aussagekraft; Plattformumsatz/CAC ist weder Gewinn noch Customer Lifetime Value.
- Im Checkout-A/B-Test waren 5.293 Kunden in beiden Gruppen vertreten. Der berechnete p-Wert ist deshalb unter Vorbehalt zu interpretieren. Die Schätzung zusätzlicher Bestellungen setzt eine unveränderte Konversionsdifferenz voraus.
- Die Modellmetriken beziehen sich auf die durchgeführte Modellbewertung. Die Prognosen für 300 neue Bestellungen sind noch keine realisierten Lieferergebnisse; die operative Wirksamkeit des Modells ist nicht nachgewiesen.
- Nächste Schritte: methodisch abgesicherter Checkout-Test, vergleichbare Kundenkohorten, kontrollierte Gutscheinexperimente und ein Pilotprojekt zur Lieferzeitprognose mit anschließender Bewertung anhand tatsächlicher Lieferungen.

## 8. Repository und Projektmaterialien

| Bereich | Inhalt |
|---|---|
| [`data/`](data/) | Datengrundlage und aufbereitete Daten |
| [`docs/`](docs/) | Datenwörterbuch, ER-Diagramm, Datenqualität und Geschäftsergebnisse |
| [`sql/`](sql/) | 47 SQL-Abfragen einschließlich der finalen Geschäftsfragen und Audits |
| [`results/csv/`](results/csv/) | SQL-Ergebnisexporte |
| [`spreadsheets/`](spreadsheets/) | CSV-Exporte der in Google Sheets bereinigten Daten |
| [`notebooks/`](notebooks/) | EDA, statistische Tests, Machine Learning, Ergebnisexporte und Bibliotheksversionen |
| [`tableau/`](tableau/) | Tableau-Arbeitsmappe, Veröffentlichungslinks und Screenshots |
| [`presentation/`](presentation/) | Deutschsprachige Abschlusspräsentation mit 16 Folien als PDF und PPTX |

### Python-Umgebung

Die verwendeten Bibliotheksversionen sind in `notebooks/requirements.txt` dokumentiert. Die Abhängigkeiten können aus dem Repository-Hauptverzeichnis installiert werden:

```bash
python -m pip install -r notebooks/requirements.txt
```

Für die Ausführung der Notebooks werden die bereitgestellten Eingabedaten benötigt. Die konkreten Dateipfade und die Ausführbarkeit in einer neuen Umgebung sind vor der Veröffentlichung zu prüfen.

### Interaktive Dashboards und weitere Links

- **Tableau Public:**
  - [Geschäftsüberblick](https://public.tableau.com:9443/views/YizhaPoruchGeschfts-undLieferanalyse20242025/Geschftsberblick?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)
  - [Lieferung](https://public.tableau.com:9443/views/YizhaPoruchGeschfts-undLieferanalyse20242025/Lieferung?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)
  - [Kunden und Marketing](https://public.tableau.com:9443/views/YizhaPoruchGeschfts-undLieferanalyse20242025/KundenundMarketing?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)
  - [Story](https://public.tableau.com:9443/views/YizhaPoruchGeschfts-undLieferanalyse20242025/YizhaPoruchGeschftsanalyse20242025?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)
- **Google Sheets:** [Datenbereinigung und Auswertung](https://docs.google.com/spreadsheets/d/1VIbxNTKbDr88GwYYig92bEcVIruHPLj2mla9pVFAbtU/edit?usp=sharing) (Zugriff gemäß Freigabeeinstellungen).
- **Abschlusspräsentation (16 Folien):** [PDF](presentation/YizhaPoruch_Final_Project.pdf) · [PowerPoint](presentation/YizhaPoruch_Final_Project.pptx).

## 9. Quellen

- Deutsche Tech Akademie: *Фінальний проєкт: аналітика сервісу доставки їжі* (Aufgabenbeschreibung und fiktiver Datensatz), insbesondere S. 1–5, 9–16 und 22–23.
- Deutsche Tech Akademie: Checkliste für das Abschlussprojekt, insbesondere die Vorgaben zu SQL, Tableau, README und Präsentation.
- SQL-Ergebnisse Nr. 28–38 und finales Audit Nr. 47; ausführliche Zuordnung in [business_findings.md](docs/business_findings.md).
- Eigene Python-Analysen: [EDA und statistische Tests](notebooks/01_eda_tests.ipynb), [Machine Learning und Lieferzeitprognose](notebooks/02_model.ipynb).

*Dieses Projekt ist eine Fallstudie zu einem fiktiven Unternehmen im Rahmen der Ausbildung an der Deutsche Tech Akademie.*
