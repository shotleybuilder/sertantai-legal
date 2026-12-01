// See https://kit.svelte.dev/docs/types#app
// for information about these interfaces
declare global {
	// The package.json version (vite.config.ts), tagged on error reports.
	const __APP_VERSION__: string;
	namespace App {
		// interface Error {}
		// interface Locals {}
		// interface PageData {}
		// interface PageState {}
		// interface Platform {}
	}
}

export {};
