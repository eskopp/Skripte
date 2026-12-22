import { describe, expect, it } from 'vitest';
import { search } from './search';

const entry = (title: string, headings: string[]) => ({
  url: title,
  title,
  kind: 'Lernzettel',
  course: 'Chemie',
  text: title,
  headings,
});

describe('search', () => {
  const entries = [entry('Schwefel', ['Säuren']), entry('Säuren und Basen', [])];

  it('ranks the title above a heading and ignores umlaut spelling', () => {
    expect(search(entries, 'saeuren').map((hit) => hit.title)).toEqual([
      'Säuren und Basen',
      'Schwefel',
    ]);
    expect(search(entries, 'saeuren')[1]!.matches).toEqual(['Säuren']);
  });

  it('requires every word', () => {
    expect(search(entries, 'schwefel basen')).toEqual([]);
    expect(search(entries, '  ')).toEqual([]);
  });
});
