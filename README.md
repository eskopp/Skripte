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

## PDF erstellen

```bash
cd Grundlagen-der-Chemie/Skripte/2026-12-09-Wasserstoffperoxid-und-Ozon
pdflatex skript.tex   # Für das Inhaltsverzeichnis dreimal ausführen
```

Die benötigten Pakete sind Bestandteil einer üblichen TeX-Live-Installation (`texlive-latex-extra`, `texlive-pictures`, `texlive-lang-german` und `lmodern` unter Debian und Ubuntu). PDF-Dateien werden nicht im Repository gespeichert. Der GitHub-Actions-Workflow `Build` kompiliert jede Hauptdatei (jede `.tex`-Datei mit `\documentclass`) und stellt die erzeugten PDFs als Artefakt `pdfs` des jeweiligen Workflow-Durchlaufs bereit (flache Namen der Form `Fach__Dokumentart__Thema.pdf`). Nach einem Merge auf `main` lädt er die PDFs nach Nextcloud hoch, getrennt nach Fach und Dokumentart: `Skripte/<Fach>/Skripte/<Thema>.pdf`, `Skripte/<Fach>/Lernskripte/<Thema>.pdf` und `Skripte/<Fach>/Lernzettel/<Thema>.pdf`.

## Fotos und Rechte

Die Skripte enthalten Ausschnitte von Fotos aus der Vorlesung (Folien, Tafelbilder, Versuche). Es sind keine Personen zu sehen, und die Metadaten (zum Beispiel der Aufnahmeort) sind entfernt. Die Inhalte der Folien und Tafelbilder stammen vom Dozenten. Beim Wissenschaftsforum sind es Standbilder von Folien aus einem Video des Vortrags. Sie gehören Prof. Kröger und den Autoren der dort zitierten Arbeiten. Die MIT-Lizenz gilt für den selbst geschriebenen Text und die selbst gezeichneten Abbildungen, nicht für Rechte Dritter an den abgebildeten Vorlesungsinhalten.

Nicht enthalten sind Tonaufnahmen und Transkripte.

Die Skripte werden von einem Studenten erstellt und können Fehler enthalten. Offene Punkte sind im Text gekennzeichnet (oranger Kasten).
