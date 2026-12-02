import type { HandleClientError } from '@sveltejs/kit/hooks';
import { captureError, initErrorTracking } from '$lib/errorTracking';

// Error tracking to GlitchTip (hub devkit errors/, #211): off unless
// VITE_SENTRY_DSN is set at build time, so dormant until legal is deployed.
initErrorTracking();

// Errors in load functions and navigation reach SvelteKit, not window.onerror.
export const handleError: HandleClientError = ({ error }) => {
	captureError(error);
};
