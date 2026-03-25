import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';
import node from '@astrojs/node';
import tailwind from '@astrojs/tailwind';

export default defineConfig({
  site: process.env.SITE_URL || 'https://taskflowai.com',
  output: 'server',
  adapter: node({ mode: 'standalone' }),
  integrations: [
    sitemap(),
    tailwind(),
  ],
  build: {
    format: 'directory',
    inlineStylesheets: 'auto',
  },
  compressHTML: true,
  server: {
    port: parseInt(process.env.PORT || '4321', 10),
    host: process.env.HOST || '0.0.0.0',
  },
  prefetch: {
    prefetchAll: true,
    defaultStrategy: 'hover',
  },
});
