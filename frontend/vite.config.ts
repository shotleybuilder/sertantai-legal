import { sveltekit } from '@sveltejs/kit/vite';
import { defineConfig } from 'vite';
import { readFileSync } from 'node:fs';

// Release version, tagged on every error report (src/lib/errorTracking).
const { version } = JSON.parse(readFileSync(new URL('./package.json', import.meta.url), 'utf8'));

export default defineConfig({
	plugins: [sveltekit()],
	define: {
		__APP_VERSION__: JSON.stringify(version)
	},
	server: {
		host: '0.0.0.0',
		port: 5175
		// Note: Electric requests now go through Phoenix backend proxy (Gatekeeper pattern)
		// at http://localhost:4003/api/electric — no Vite proxy needed
	},
	optimizeDeps: {
		exclude: ['@electric-sql/pglite']
	},
	ssr: {
		noExternal: ['@tanstack/svelte-query', 'svelte-table-views-sidebar']
	}
});
