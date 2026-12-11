# Skripte

LaTeX-Quelldateien meiner Skripte zu Universitätsvorlesungen. Für jedes Modul gibt es einen eigenen Ordner und für jede Vorlesung einen Unterordner. Die Skripte dienen der Nachbereitung der Vorlesungen: Sie erklären die Inhalte in verständlichen Worten und schließen mit Übungsaufgaben und Lösungen ab.

```
Grundlagen-der-Chemie/
  2026-12-11-Quantenmechanik-und-Atomorbitale/
    skript.tex
    kapitel/
    bilder/
  2026-12-09-Wasserstoffperoxid-und-Ozon/
    skript.tex        Hauptdatei
    kapitel/          ein Kapitel je Datei
    bilder/           Fotos aus der Vorlesung (Ausschnitte)
  2026-11-27-Bohr-Modell-und-Spektroskopie/
    skript.tex
    kapitel/
    bilder/
Experimentalphysik-1/
  2026-12-09-Rotation-um-freie-Achsen/
    skript.tex
    kapitel/
    bilder/
Wissenschaftsforum/
  2026-12-09-Chiralitaet-CISS/
    skript.tex
    kapitel/
    bilder/           Standbilder von Folien aus dem Video des Vortrags
```

## PDF erstellen

```bash
cd Grundlagen-der-Chemie/2026-12-09-Wasserstoffperoxid-und-Ozon
pdflatex skript.tex   # Für das Inhaltsverzeichnis dreimal ausführen
```

Die benötigten Pakete sind Bestandteil einer üblichen TeX-Live-Installation (`texlive-latex-extra`, `texlive-pictures`, `texlive-lang-german` und `lmodern` unter Debian und Ubuntu). PDF-Dateien werden nicht im Repository gespeichert. Der GitHub-Actions-Workflow `Build` kompiliert jede Hauptdatei (jede `.tex`-Datei mit `\documentclass`) und stellt die erzeugten PDFs als Artefakt `pdfs` des jeweiligen Workflow-Durchlaufs bereit.

## Fotos und Rechte

Die Skripte enthalten Ausschnitte von Fotos aus der Vorlesung (Folien, Tafelbilder, Versuche). Es sind keine Personen zu sehen, und die Metadaten (zum Beispiel der Aufnahmeort) sind entfernt. Die Inhalte der Folien und Tafelbilder stammen vom Dozenten. Beim Wissenschaftsforum sind es Standbilder von Folien aus einem Video des Vortrags. Sie gehören dem Referenten und den Autoren der dort zitierten Arbeiten. Die MIT-Lizenz gilt für den selbst geschriebenen Text und die selbst gezeichneten Abbildungen, nicht für Rechte Dritter an den abgebildeten Vorlesungsinhalten.

Nicht enthalten sind Tonaufnahmen und Transkripte.

Die Skripte werden von einem Studenten erstellt und können Fehler enthalten. Offene Punkte sind im Text gekennzeichnet (oranger Kasten).
