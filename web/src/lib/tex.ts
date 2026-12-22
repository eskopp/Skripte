import katex from 'katex';

export interface TitleBlock {
  course: string;
  title: string;
  fields: Record<string, string>;
  date: string;
}

export interface Heading {
  level: number;
  text: string;
  html: string;
}

const MONTHS = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];

const MACROS = {
  '\\chem': '\\mathrm{#1}',
  '\\oz': '\\mathrm{#1}',
  '\\vect': '\\vec{#1}',
  '\\tens': '\\boldsymbol{#1}',
};

export const stripComments = (tex: string) => tex.replace(/(^|[^\\])%.*$/gm, '$1');

/** The text between the braces that open at `start`, and the position behind them. */
export function group(tex: string, start: number): [string, number] {
  let depth = 0;
  for (let i = start; i < tex.length; i += 1) {
    if (tex[i] === '\\') i += 1;
    else if (tex[i] === '{') depth += 1;
    else if (tex[i] === '}' && (depth -= 1) === 0) return [tex.slice(start + 1, i), i + 1];
  }
  throw new Error(`Unbalanced braces: ${tex.slice(start, start + 80)}`);
}

const escapeHtml = (text: string) =>
  text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

function plain(tex: string): string {
  return tex
    .replace(/\\(?:enquote)\{((?:[^{}]|\{[^{}]*\})*)\}/g, '„$1“')
    .replace(/\\(?:chem|oz|textbf|emph|textit|mbox)\{([^{}]*)\}/g, '$1')
    .replace(/\\(?:label|ref|zeit|index)\{[^{}]*\}/g, '')
    .replace(/\\\\(\[[^\]]*\])?/g, ' ')
    .replace(/\\([&%#_])/g, '$1')
    .replace(/\\[,;: ]|~/g, ' ')
    .replace(/---?/g, '–')
    .replace(/\\[a-zA-Z]+\*?|[{}]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

/** A heading as plain text for searching and as HTML with the formulas set. */
export function inline(tex: string): { text: string; html: string } {
  let source = tex;
  for (let at = source.indexOf('\\texorpdfstring'); at >= 0;) {
    const [shown, afterShown] = group(source, source.indexOf('{', at));
    const [, end] = group(source, source.indexOf('{', afterShown));
    source = source.slice(0, at) + shown + source.slice(end);
    at = source.indexOf('\\texorpdfstring');
  }
  const parts = source.split(/(?<!\\)\$/);
  const text = parts
    .map((part, i) =>
      i % 2 ? plain(part.replace(/\\([a-zA-Z]+)/g, '$1').replace(/[_^]/g, '')) : ` ${plain(part)} `,
    )
    .join('');
  const html = parts
    .map((part, i) =>
      i % 2
        ? katex.renderToString(part, { macros: { ...MACROS }, output: 'mathml' })
        : escapeHtml(plain(part)).replace(/^/, /^[\s~]/.test(part) ? ' ' : '') +
          (/[\s~]$/.test(part) ? ' ' : ''),
    )
    .join('');
  return { text: text.replace(/\s+/g, ' ').trim(), html: html.trim() };
}

export function isoDate(german: string): string {
  const match = german.match(/(\d{1,2})\.\s*(\p{L}+)\s+(\d{4})/u);
  const month = match ? MONTHS.indexOf(match[2]!) + 1 : 0;
  if (!match || !month) throw new Error(`Not a date: ${german}`);
  return `${match[3]}-${String(month).padStart(2, '0')}-${match[1]!.padStart(2, '0')}`;
}

export function titleBlock(tex: string): TitleBlock {
  const source = stripComments(tex);
  const at = source.search(/^\\title\{/m);
  if (at < 0) throw new Error('No \\title');
  const [title] = group(source, source.indexOf('{', at));
  const lines = title.split(/\\\\(?:\[[^\]]*\])?/);
  const author = group(source, source.indexOf('{', source.indexOf('\\author', at)))[0];
  const fields = Object.fromEntries(
    Array.from(author.matchAll(/^\s*([^&\n]+?):\s*&\s*(.+?)(?:\\\\.*)?$/gm), (match) => [
      plain(match[1]!),
      plain(match[2]!),
    ]),
  );
  const held = fields['Vorlesung vom'] ?? fields['Vortrag vom'];
  if (lines.length < 2 || !held) throw new Error('Title block lacks course, topic or date');
  return {
    course: plain(lines[0]!),
    title: plain(lines[lines.length - 1]!.replace(/\\(large|Large)/g, '')),
    fields,
    date: isoDate(held),
  };
}

export function summary(tex: string): string | undefined {
  const line = tex.match(/^% Kurzbeschreibung:\s*(.+)$/m)?.[1];
  return line ? plain(line) : undefined;
}

/** Chapters and sections in document order; `read` returns the text of an input file. */
export function headings(tex: string, read: (path: string) => string): Heading[] {
  const expand = (source: string): string =>
    stripComments(source).replace(/\\(?:input|include)\{([^}]+)\}/g, (_, path: string) =>
      expand(read(path.endsWith('.tex') ? path : `${path}.tex`)),
    );
  const source = expand(tex);
  const body = source.slice(Math.max(0, source.indexOf('\\begin{document}')));
  const levels = /\\chapter/.test(body) ? ['chapter', 'section'] : ['section', 'subsection'];
  const found: Heading[] = [];
  for (const match of body.matchAll(/\\(chapter|section|subsection)\*?(?=[[{])/g)) {
    const level = levels.indexOf(match[1]!);
    if (level < 0) continue;
    let open = match.index + match[0].length;
    if (body[open] === '[') open = body.indexOf(']', open) + 1;
    found.push({ level, ...inline(group(body, open)[0]) });
  }
  return found;
}
