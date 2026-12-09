# Skripte

LaTeX sources of my scripts for university lectures, one folder per course and one subfolder per lecture. A script is made for revising a lecture: it explains the content in simple words and ends with exercises and solutions.

```
Grundlagen-der-Chemie/
  2026-12-09-Wasserstoffperoxid-und-Ozon/
    skript.tex
```

## Build

```bash
cd Grundlagen-der-Chemie/2026-12-09-Wasserstoffperoxid-und-Ozon
pdflatex skript.tex   # run it three times for the table of contents
```

The packages come with a normal TeX Live installation (`texlive-latex-extra`, `texlive-pictures`, `texlive-lang-german` and `lmodern` on Debian and Ubuntu). PDFs are not stored in the repository. The workflow `Build` builds every `.tex` file and attaches the PDFs to the run as the artifact `pdfs`.

## What is not here

No photos of slides or the blackboard, no recordings and no transcripts. The scripts are written in my own words, and the figures are drawn with TikZ.

The scripts are written by a student and may contain mistakes. Open points are marked in the text.
