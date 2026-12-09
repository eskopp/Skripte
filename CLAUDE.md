# Rules for this repository

- Only LaTeX sources, the README and the workflow are stored. No built PDFs, no photos, no recordings, no transcripts.
- Figures are drawn with TikZ. Use only packages of a normal TeX Live installation, no `chemfig`, `mhchem` or `siunitx`.
- Layout: `<Course>/<date>-<topic>/skript.tex`, folder names with hyphens.
- Language: German, simple words, formal and clean definitions. No dashes as punctuation (Gedankenstriche).
- Mark anything that is not certain in a box "Noch nicht sicher". Do not guess facts.
- Never name other people (lecturers, fellow students) and never add contact data.
- Build locally with `pdflatex` three times before every commit.
- Changes go through pull requests with auto-merge (squash). The PR title becomes the commit title. The check `build` must pass before GitHub merges.
- Dependabot updates the GitHub Actions weekly. Patch and minor updates merge on their own, major updates need a manual review.
