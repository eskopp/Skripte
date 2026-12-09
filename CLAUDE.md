# Rules for this repository

- Stored are LaTeX sources, the README, the workflow and photos from the lecture. No built PDFs, no recordings, no transcripts.
- Photos: crop them so that no person is visible, remove all metadata (`magick ... -strip`), keep them small (about 1500 px wide). Slides and boards belong to the lecturer, so the README states that the licence does not cover them.
- Figures are drawn with TikZ. Use only packages of a normal TeX Live installation, no `chemfig`, `mhchem` or `siunitx`.
- Layout: `<Course>/<date>-<topic>/skript.tex` with chapters in `kapitel/` and photos in `bilder/`, folder names with hyphens. Every main file starts with `\documentclass`, the workflow builds only those.
- Language: German, simple words, formal and clean definitions. No dashes as punctuation (Gedankenstriche).
- Mark anything that is not certain in a box "Noch nicht sicher". Do not guess facts.
- Never name other people (lecturers, fellow students) and never add contact data.
- Separate lecture content (plain text), own additions from the literature (green box) and uncertain reconstructions (orange box). Add recording time stamps to lecture statements.
- Build locally with `pdflatex` three times before every commit.
- Changes go through pull requests with auto-merge (squash). The PR title becomes the commit title. The check `build` must pass before GitHub merges.
- Dependabot updates the GitHub Actions weekly. Patch and minor updates merge on their own, major updates need a manual review.
