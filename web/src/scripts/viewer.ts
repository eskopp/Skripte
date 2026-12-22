import {
  getDocument,
  GlobalWorkerOptions,
  type PDFDocumentProxy,
} from 'pdfjs-dist/legacy/build/pdf.mjs';
import worker from 'pdfjs-dist/legacy/build/pdf.worker.min.mjs?url';

GlobalWorkerOptions.workerSrc = worker;

async function renderPage(pdf: PDFDocumentProxy, holder: HTMLElement, number: number) {
  const page = await pdf.getPage(number);
  const scale = (holder.clientWidth / page.getViewport({ scale: 1 }).width) * devicePixelRatio;
  const viewport = page.getViewport({ scale });
  const canvas = document.createElement('canvas');
  canvas.width = viewport.width;
  canvas.height = viewport.height;
  canvas.setAttribute('role', 'img');
  canvas.setAttribute('aria-label', `Seite ${number}`);
  holder.style.aspectRatio = `${viewport.width} / ${viewport.height}`;
  await page.render({ canvas, viewport }).promise;
  holder.replaceChildren(canvas);
}

async function show(section: HTMLElement) {
  const status = section.querySelector('[data-status]')!;
  try {
    const pdf = await getDocument({ url: section.dataset.pdf! }).promise;
    status.textContent = `${pdf.numPages} Seiten`;
    // Pages are drawn when they come near the screen and dropped again, long scripts stay light.
    const observer = new IntersectionObserver(
      (entries) => {
        for (const { target, isIntersecting } of entries) {
          const holder = target as HTMLElement;
          if (isIntersecting && !holder.dataset.drawn) {
            holder.dataset.drawn = 'yes';
            void renderPage(pdf, holder, Number(holder.dataset.page));
          } else if (!isIntersecting && holder.querySelector('canvas')) {
            delete holder.dataset.drawn;
            holder.replaceChildren();
          }
        }
      },
      { rootMargin: '1200px 0px' },
    );
    for (let number = 1; number <= pdf.numPages; number += 1) {
      const holder = document.createElement('div');
      holder.className = 'page';
      holder.dataset.page = String(number);
      section.append(holder);
      observer.observe(holder);
    }
  } catch (error) {
    console.error(error);
    status.textContent = 'Die Vorschau lässt sich nicht anzeigen. Bitte das PDF öffnen.';
  }
}

const section = document.querySelector<HTMLElement>('[data-pdf]');
if (section) void show(section);
