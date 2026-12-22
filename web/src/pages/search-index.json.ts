import { lectures } from '../lib/catalog';
import { href } from '../lib/site';

export const GET = () =>
  Response.json(
    lectures.flatMap((lecture) =>
      lecture.documents.map((document) => ({
        url: href(`/${lecture.course}/${lecture.topic}/${document.kind.slug}/`),
        title: document.title,
        kind: document.kind.label,
        course: lecture.courseName,
        text: [
          document.title,
          lecture.courseName,
          document.kind.label,
          lecture.summary ?? '',
          ...Object.values(document.fields),
        ].join(' '),
        headings: document.headings.map((heading) => heading.text),
      })),
    ),
  );
