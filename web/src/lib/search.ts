export interface Entry {
  url: string;
  title: string;
  kind: string;
  course: string;
  text: string;
  headings: string[];
}

export interface Hit extends Entry {
  matches: string[];
}

const fold = (text: string) =>
  text
    .toLocaleLowerCase('de')
    .replace(/ä/g, 'ae')
    .replace(/ö/g, 'oe')
    .replace(/ü/g, 'ue')
    .replace(/ß/g, 'ss')
    .replace(/_/g, '');

/** Every word has to occur; documents matching in title or description come first. */
export function search(entries: readonly Entry[], query: string): Hit[] {
  const words = fold(query).split(/\s+/).filter(Boolean);
  if (!words.length) return [];
  return entries
    .map((entry) => {
      const text = fold(entry.text);
      const all = `${text} ${fold(entry.headings.join(' '))}`;
      if (!words.every((word) => all.includes(word))) return undefined;
      const matches = entry.headings.filter((heading) =>
        words.some((word) => fold(heading).includes(word)),
      );
      const score = words.filter((word) => text.includes(word)).length;
      return { score, hit: { ...entry, matches: matches.slice(0, 4) } };
    })
    .filter((result) => result !== undefined)
    .sort((a, b) => b.score - a.score)
    .map((result) => result.hit);
}
