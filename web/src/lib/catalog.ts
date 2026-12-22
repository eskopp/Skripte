import { execFileSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { headings, summary, titleBlock, type Heading, type TitleBlock } from './tex';

export const KINDS = [
  { folder: 'Skripte', file: 'skript', slug: 'langfassung', label: 'Langfassung' },
  { folder: 'Lernskripte', file: 'lernskript', slug: 'lernskript', label: 'Lernskript' },
  { folder: 'Lernzettel', file: 'lernzettel', slug: 'lernzettel', label: 'Lernzettel' },
] as const;

export type Kind = (typeof KINDS)[number];

export interface Document extends TitleBlock {
  kind: Kind;
  headings: Heading[];
  summary?: string;
  updated: string;
  source: string;
  pdf?: { file: string; name: string; megabytes: number };
}

export interface Lecture {
  course: string;
  courseName: string;
  topic: string;
  title: string;
  date: string;
  summary?: string;
  documents: Document[];
}

const ROOT = resolve(process.cwd(), '..');
const REPOSITORY = 'https://github.com/eskopp/Skripte';

const folders = (path: string) =>
  existsSync(path)
    ? readdirSync(path, { withFileTypes: true })
        .filter((entry) => entry.isDirectory())
        .map((entry) => entry.name)
    : [];

function lastChange(folder: string): string {
  const date = execFileSync(
    'git',
    ['log', '-1', '--no-show-signature', '--format=%cs', '--', folder],
    { cwd: ROOT, encoding: 'utf8' },
  ).trim();
  return date || new Date().toISOString().slice(0, 10);
}

function readDocument(course: string, kind: Kind, topic: string): Document | undefined {
  const folder = join(course, kind.folder, topic);
  const main = join(ROOT, folder, `${kind.file}.tex`);
  if (!existsSync(main)) return undefined;
  const tex = readFileSync(main, 'utf8');
  const file = `${course}__${kind.folder}__${topic}.pdf`;
  const pdfPath = resolve(process.cwd(), 'public/pdf', file);
  if (process.env.REQUIRE_PDFS && !existsSync(pdfPath)) throw new Error(`Missing PDF: ${file}`);
  try {
    return {
      ...titleBlock(tex),
      kind,
      headings: headings(tex, (path) => readFileSync(join(ROOT, folder, path), 'utf8')),
      summary: summary(tex),
      updated: lastChange(folder),
      source: `${REPOSITORY}/blob/main/${folder}/${kind.file}.tex`,
      pdf: existsSync(pdfPath)
        ? {
            file,
            name: `${topic}-${kind.slug}.pdf`,
            megabytes: statSync(pdfPath).size / 1e6,
          }
        : undefined,
    };
  } catch (error) {
    throw new Error(`${folder}: ${(error as Error).message}`, { cause: error });
  }
}

function readCatalog(): Lecture[] {
  const lectures: Lecture[] = [];
  for (const course of folders(ROOT)) {
    const topics = new Set(KINDS.flatMap((kind) => folders(join(ROOT, course, kind.folder))));
    for (const topic of topics) {
      const documents = KINDS.flatMap((kind) => readDocument(course, kind, topic) ?? []);
      const first = documents[0];
      if (!first) continue;
      lectures.push({
        course,
        courseName: first.course,
        topic,
        title: first.title,
        date: first.date,
        summary: documents.find((document) => document.summary)?.summary,
        documents,
      });
    }
  }
  return lectures.sort(
    (a, b) => a.courseName.localeCompare(b.courseName, 'de') || b.date.localeCompare(a.date),
  );
}

export const lectures = readCatalog();

export const courses = [...new Set(lectures.map((lecture) => lecture.course))].map((course) => {
  const own = lectures.filter((lecture) => lecture.course === course);
  return { course, name: own[0]!.courseName, lectures: own };
});
