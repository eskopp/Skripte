# Skripte

LaTeX-Quelldateien meiner Skripte zu Universitätsvorlesungen. Für jedes Modul gibt es einen eigenen Ordner und für jede Vorlesung einen Unterordner. Die Skripte dienen der Nachbereitung der Vorlesungen: Sie erklären die Inhalte in verständlichen Worten und schließen mit Übungsaufgaben und Lösungen ab.

```
Grundlagen-der-Chemie/
  2026-12-09-Wasserstoffperoxid-und-Ozon/
    skript.tex
```

## PDF erstellen

```bash
cd Grundlagen-der-Chemie/2026-12-09-Wasserstoffperoxid-und-Ozon
pdflatex skript.tex   # Für das Inhaltsverzeichnis dreimal ausführen
```

Die benötigten Pakete sind Bestandteil einer üblichen TeX-Live-Installation (`texlive-latex-extra`, `texlive-pictures`, `texlive-lang-german` und `lmodern` unter Debian und Ubuntu). PDF-Dateien werden nicht im Repository gespeichert. Der GitHub-Actions-Workflow `Build` kompiliert jede `.tex`-Datei und stellt die erzeugten PDFs als Artefakt `pdfs` des jeweiligen Workflow-Durchlaufs bereit.

## Was hier nicht enthalten ist

Keine Fotos von Vorlesungsfolien oder Tafelbildern, keine Aufnahmen und keine Transkripte. Die Skripte sind in eigenen Worten verfasst, die Abbildungen werden mit TikZ erstellt.

Die Skripte werden von einem Studenten erstellt und können Fehler enthalten. Offene Punkte sind im Text gekennzeichnet.
