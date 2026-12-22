import sitemap from '@astrojs/sitemap';
import { defineConfig } from 'astro/config';

// The workflow passes the address of GitHub Pages, so a custom domain needs no change here.
const url = new URL(process.env.PAGES_URL || 'https://eskopp.github.io/Skripte');

export default defineConfig({
  site: url.origin,
  base: url.pathname.replace(/\/$/, '') || '/',
  trailingSlash: 'always',
  integrations: [sitemap()],
});
