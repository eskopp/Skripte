const base = import.meta.env.BASE_URL.replace(/\/$/, '');

export const href = (path = '/') => `${base}${path}`;

export const germanDate = (iso: string) =>
  new Date(`${iso}T12:00:00Z`).toLocaleDateString('de-DE', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  });
