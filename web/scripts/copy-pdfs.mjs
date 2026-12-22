import { cpSync, existsSync, rmSync } from 'node:fs';

const source = process.env.PDF_DIR;
rmSync('public/pdf', { recursive: true, force: true });
if (source) {
  if (!existsSync(source)) throw new Error(`PDF_DIR ${source} does not exist`);
  cpSync(source, 'public/pdf', { recursive: true, filter: (path) => !/\.(?!pdf$)\w+$/.test(path) });
}
