# Skripte

LaTeX-Quelldateien meiner Skripte zu Universitätsvorlesungen. Für jedes Modul gibt es einen eigenen Ordner und für jede Vorlesung einen Unterordner. Die Langfassungen dokumentieren die Vorlesungen und erklären die Inhalte in verständlichen Worten. Die Lernskripte sind eigenständig verständliche Fassungen für das Lernen und die Klausurvorbereitung. Beide schließen mit Übungsaufgaben und Lösungen ab. Die Lernzettel sind kompakte Zusammenfassungen von zwei bis vier Seiten für die letzten Tage vor der Klausur: Definitionen, Formeln mit Einheiten und Gültigkeit, Merksätze, typische Fehler und kurze Wissensfragen mit knappen Antworten, aber ohne ausführliche Herleitungen.

```
<Fach>/
  Skripte/
    <Datum>-<Thema>/
      skript.tex        Langfassung: vollständiges Vorlesungsskript
      kapitel/          ein Kapitel je Datei
      bilder/           Fotos aus der Vorlesung (Ausschnitte)
  Lernskripte/
    <Datum>-<Thema>/
      lernskript.tex    Lernfassung: eigenständig verständlich, zum Lernen und für die Klausurvorbereitung
      kapitel/          die Bilder der Langfassung werden per relativem Pfad eingebunden
  Lernzettel/
    <Datum>-<Thema>/
      lernzettel.tex    Lernzettel: 2 bis 4 Seiten zum Wiederholen, ohne Herleitungen
```

Fächer: `Grundlagen-der-Chemie`, `Experimentalphysik-1`, `Wissenschaftsforum` (Vortrag).

## Website

Unter `web/` liegt eine statische Website (Astro, TypeScript), die alle Dokumente als Bibliothek anbietet: nach Modul und Vorlesung geordnet, mit Vorschau, Download, Inhaltsübersicht und Suche. Es gibt keine zweite Inhaltsliste. Die Website liest beim Bauen die Ordner und die `.tex`-Dateien:

- Modul, Thema, Datum, Vortragende und Semester stammen aus `\title` und der Tabelle in `\author`.
- Die Beschreibung ist die Zeile `% Kurzbeschreibung:` der Langfassung.
- Die Inhaltsübersicht besteht aus den Kapiteln und Abschnitten.
- Das Aktualisierungsdatum ist der letzte Commit im Ordner des Dokuments.

Ein Dokument mit unvollständigem Titelblock lässt den Build mit Angabe des Ordners fehlschlagen. Wann die Website veröffentlicht wird, steht unter „Wie der Build funktioniert“. Die Adresse (auch eine eigene Domain) stellt man in den Pages-Einstellungen ein, am Code ändert sich nichts.

```bash
cd web
npm ci
npm run dev      # Vorschau ohne PDFs
PDF_DIR=/pfad/zu/den/pdfs npm run build   # mit PDFs, Namen wie im Artefakt
npm run verify   # Format, Typen, Tests, Build
```

## PDF erstellen

```bash
cd Grundlagen-der-Chemie/Skripte/2026-12-09-Wasserstoffperoxid-und-Ozon
pdflatex skript.tex   # Für das Inhaltsverzeichnis dreimal ausführen
```

Die benötigten Pakete sind Bestandteil einer üblichen TeX-Live-Installation (`texlive-latex-extra`, `texlive-pictures`, `texlive-lang-german` und `lmodern` unter Debian und Ubuntu). PDF-Dateien werden nicht im Repository gespeichert.

## Wie der Build funktioniert

Alles steht in [`.github/workflows/build.yml`](.github/workflows/build.yml), eigene Skripte gibt es nicht.

**Wann veröffentlicht wird**

- **Jede Nacht** um 3:17 Uhr (im Sommer 4:17), wenn es seit dem letzten Release neue Commits gibt. GitHub startet geplante Läufe manchmal später.
- **Sofort:** unter Actions `Build`, „Run workflow“.
- Ein Push allein veröffentlicht nichts. Ein Pull Request prüft nur, ob alles baut.

**Was dann passiert**

1. `check`: Gibt es etwas Neues?
2. `build`: [`latexmk`](https://ctan.org/pkg/latexmk) baut im TeX-Live-Container **alle** Dokumente. Die PDFs werden nach `dist/` (`Fach__Dokumentart__Thema.pdf`, für die Website) und `upload/` (`Fach/Dokumentart/Thema.pdf`, für die Nextcloud) kopiert, dann wird die Website gebaut.
3. `deploy` veröffentlicht die Website, `nextcloud` lädt die PDFs mit `rclone` nach `Skripte/` hoch. Gelöscht wird dort nie etwas.
4. `release`: Nur wenn beides geklappt hat, entsteht ein Release mit Datum und Uhrzeit. Es markiert den veröffentlichten Stand und enthält keine PDFs.

### Lokal ausprobieren

So wie im Workflow, mit dem TeX Live aus `.github/texlive/Dockerfile`:

```bash
docker build --tag texlive .github/texlive
docker run --rm --user "$(id -u):$(id -g)" --env HOME=/tmp --volume "$PWD:/work" --workdir /work texlive \
  sh -c 'latexmk -pdf -cd -halt-on-error -interaction=nonstopmode */Skripte/*/skript.tex */Lernskripte/*/lernskript.tex */Lernzettel/*/lernzettel.tex'
```

### Wenn etwas nicht stimmt

- **Ein Lauf ist rot:** unter Actions den roten Job öffnen. Bei `build`, Schritt „Build all documents“, steht der LaTeX-Fehler. Nach der Korrektur läuft es in der nächsten Nacht erneut, oder sofort mit „Run workflow“.
- **Nur `nextcloud` ist rot:** Die Website ist trotzdem aktuell. Die nächste Nacht holt den Upload nach.
- **Seit 60 Tagen nichts passiert:** GitHub schaltet den Zeitplan ab, unter Actions lässt er sich wieder einschalten.
- **Neues TeX Live:** Dependabot prüft wöchentlich und öffnet einen Pull Request, der den Digest in `.github/texlive/Dockerfile` ändert. Er wird nicht automatisch gemergt. Vor dem Mergen die PDFs ansehen: Im Lauf des Pull Requests liegen sie unten im Artefakt `pdfs`. Umbrüche und Abstände können sich ändern, obwohl alles baut.

## Fotos und Rechte

Die Skripte enthalten Ausschnitte von Fotos aus der Vorlesung (Folien, Tafelbilder, Versuche). Es sind keine Personen zu sehen, und die Metadaten (zum Beispiel der Aufnahmeort) sind entfernt. Die Inhalte der Folien und Tafelbilder stammen vom Dozenten. Beim Wissenschaftsforum sind es Standbilder von Folien aus einem Video des Vortrags. Sie gehören Prof. Kröger und den Autoren der dort zitierten Arbeiten. Die MIT-Lizenz gilt für den selbst geschriebenen Text und die selbst gezeichneten Abbildungen, nicht für Rechte Dritter an den abgebildeten Vorlesungsinhalten.

Nicht enthalten sind Tonaufnahmen und Transkripte.

Die Skripte werden von einem Studenten erstellt und können Fehler enthalten. Offene Punkte sind im Text gekennzeichnet (oranger Kasten).
