import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';
import { vitePreprocess } from '@sveltejs/vite-plugin-svelte';
import tailwindcss from '@tailwindcss/vite';
import { defineConfig } from 'vite';
import { readFileSync } from 'node:fs';

// Release version, tagged on every error report (src/lib/errorTracking).
const { version } = JSON.parse(readFileSync(new URL('./package.json', import.meta.url), 'utf8'));

export default defineConfig({
	plugins: [
		tailwindcss(),
		// SvelteKit 3 takes its config here; svelte.config.js is no longer read.
		// (Its node_modules warning filter went too: vite-plugin-svelte 7 logs
		// warnings from node_modules only at debug level.)
		sveltekit({
			preprocess: vitePreprocess(),
			// Kit 3 replaced $lib with #lib; keep $lib, as the hub and SIF do.
			alias: { $lib: 'src/lib' },
			adapter: adapter({
				pages: 'build',
				assets: 'build',
				fallback: 'index.html',
				precompress: false,
				strict: true
			})
		})
	],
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
