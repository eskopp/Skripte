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

Ein Dokument mit unvollständigem Titelblock lässt den Build mit Angabe des Ordners fehlschlagen. Der Workflow `Build` kompiliert zuerst die PDFs, lädt sie wie bisher nach Nextcloud und baut danach die Website mit den PDFs. Nach einem Merge auf `main` veröffentlicht er sie über GitHub Pages. Die Adresse (auch eine eigene Domain) stellt man in den Pages-Einstellungen ein, am Code ändert sich nichts.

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

Alles steht in [`.github/workflows/build.yml`](.github/workflows/build.yml), eigene Skripte gibt es nicht. Der Workflow `Build` macht der Reihe nach:

1. **Letzten Stand holen.** PDFs und Hilfsdateien des vorigen Laufs kommen aus dem Cache von GitHub.
2. **Bauen.** [`latexmk`](https://ctan.org/pkg/latexmk) läuft im TeX-Live-Container über alle Dokumente. Es hat sich gemerkt, welche Dateien jedes Dokument gelesen hat, und baut nur dort neu, wo sich deren Inhalt geändert hat.
3. **Einsammeln.** Die PDFs werden nach `dist/` (flache Namen `Fach__Dokumentart__Thema.pdf`, für Website und Artefakt) und `upload/` (Ordner `Fach/Dokumentart/Thema.pdf`) kopiert.
4. **Hochladen**, nur auf `main`. [`rclone copy`](https://rclone.org/commands/rclone_copy/) schickt nach `Skripte/` in der Nextcloud, was dort fehlt oder anders ist. Gelöscht wird dort nie etwas.
5. **Website bauen und veröffentlichen.**

### Lokal ausprobieren

So wie im Workflow, mit dem Image aus `TEXLIVE_IMAGE` in `build.yml`:

```bash
docker run --rm --user "$(id -u):$(id -g)" --env HOME=/tmp --volume "$PWD:/work" --workdir /work <TEXLIVE_IMAGE> \
  sh -c 'latexmk -pdf -cd -halt-on-error -interaction=nonstopmode */Skripte/*/skript.tex */Lernskripte/*/lernskript.tex */Lernzettel/*/lernzettel.tex'
```

### Wenn etwas nicht stimmt

- **Ein Build schlägt fehl:** Im Log des Schritts „Build the changed documents“ steht der LaTeX-Fehler.
- **Ein PDF ist veraltet oder fehlt in der Nextcloud:** unter Actions `Build`, „Run workflow“ mit `rebuild` auf `main` starten. Das baut alles neu und lädt alles hoch.
- **Neues TeX Live:** den Digest in `TEXLIVE_IMAGE` ändern. Jede Änderung an `build.yml` baut einmal alles neu.
- **Alte Läufe** nicht erneut starten, sie würden ältere PDFs veröffentlichen.

## Fotos und Rechte

Die Skripte enthalten Ausschnitte von Fotos aus der Vorlesung (Folien, Tafelbilder, Versuche). Es sind keine Personen zu sehen, und die Metadaten (zum Beispiel der Aufnahmeort) sind entfernt. Die Inhalte der Folien und Tafelbilder stammen vom Dozenten. Beim Wissenschaftsforum sind es Standbilder von Folien aus einem Video des Vortrags. Sie gehören Prof. Kröger und den Autoren der dort zitierten Arbeiten. Die MIT-Lizenz gilt für den selbst geschriebenen Text und die selbst gezeichneten Abbildungen, nicht für Rechte Dritter an den abgebildeten Vorlesungsinhalten.

Nicht enthalten sind Tonaufnahmen und Transkripte.

Die Skripte werden von einem Studenten erstellt und können Fehler enthalten. Offene Punkte sind im Text gekennzeichnet (oranger Kasten).
