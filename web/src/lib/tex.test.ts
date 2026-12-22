import { describe, expect, it } from 'vitest';
import { headings, inline, summary, titleBlock } from './tex';

const document = String.raw`% Kurzbeschreibung: Schwefel und seine Säuren.
\title{Grundlagen der Chemie\\[0.4em]\Large Skript zur Vorlesung vom 6.~März 2027\\[0.2em]Schwefel: \enquote{Allotropie}}
\author{%
  \begin{tabular}{r@{\hspace{1em}}l}
    Fach: & Grundlagen der Chemie\\
    Vorlesung vom: & 6.~März 2027\\
    Gehalten von: & Prof. Scharff
  \end{tabular}\\
  \rule{0pt}{3em}Zum Nacharbeiten}
\date{}
\begin{document}
\chapter{Ring}
% \chapter{Alt}
\input{kapitel/a}
\end{document}`;

describe('titleBlock', () => {
  it('reads course, topic, people and date', () => {
    expect(titleBlock(document)).toEqual({
      course: 'Grundlagen der Chemie',
      title: 'Schwefel: „Allotropie“',
      date: '2027-03-06',
      fields: {
        Fach: 'Grundlagen der Chemie',
        'Vorlesung vom': '6. März 2027',
        'Gehalten von': 'Prof. Scharff',
      },
    });
    expect(summary(document)).toBe('Schwefel und seine Säuren.');
  });

  it('fails loudly on a document without the block', () => {
    expect(() => titleBlock(String.raw`\title{Nur ein Titel}\author{}`)).toThrow();
  });
});

describe('headings', () => {
  it('follows inputs and ignores comments', () => {
    const found = headings(document, () => String.raw`\section*{Der \chem{S_8}-Ring}`);
    expect(found.map((h) => [h.level, h.text])).toEqual([
      [0, 'Ring'],
      [1, 'Der S_8-Ring'],
    ]);
  });

  it('sets formulas and takes the printed variant of texorpdfstring', () => {
    const { html, text } = inline(String.raw`Winkel \texorpdfstring{$\omega$}{w} <klein>`);
    expect(html).toContain('<math');
    expect(html).toContain('&lt;klein&gt;');
    expect(text).toBe('Winkel omega <klein>');
  });
});
