import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// Dev server on :3000 (matches CLIENT_ORIGIN) with /api proxied to the
// Express backend on :4000 — no CORS problems in development.
export default defineConfig({
  plugins: [react()],
  server: {
    port: 3000,
    proxy: {
      '/api': 'http://localhost:4000',
    },
  },
});
