/*! coi-serviceworker — minimal COOP/COEP polyfill via Service Worker.
Re-serves every same-origin response with the headers needed for
crossOriginIsolated (Cross-Origin-Opener-Policy / Cross-Origin-Embedder-Policy)
on static hosts that do not let you set custom response headers
(e.g. GitHub Pages) — needed for Godot's threaded Web export (SharedArrayBuffer).
Registers itself, then reloads the page ONCE if it's still not isolated
(checked directly via window.crossOriginIsolated — not inferred from whether
a controller is present, which can be true on a load whose own response still
didn't go through the worker). A single sessionStorage flag stops it from
reloading more than once if isolation still can't be achieved. */
(() => {
	if (typeof window === "undefined") {
		// Running as the Service Worker itself.
		self.addEventListener("install", () => self.skipWaiting());
		self.addEventListener("activate", (event) => event.waitUntil(self.clients.claim()));

		self.addEventListener("fetch", (event) => {
			const req = event.request;
			if (req.cache === "only-if-cached" && req.mode !== "same-origin") {
				return;
			}
			event.respondWith(
				fetch(req)
					.then((response) => {
						if (response.status === 0) {
							return response;
						}
						const newHeaders = new Headers(response.headers);
						newHeaders.set("Cross-Origin-Embedder-Policy", "require-corp");
						newHeaders.set("Cross-Origin-Opener-Policy", "same-origin");
						newHeaders.set("Cross-Origin-Resource-Policy", "cross-origin");
						return new Response(response.body, {
							status: response.status,
							statusText: response.statusText,
							headers: newHeaders,
						});
					})
					.catch((e) => console.error("[coi-serviceworker] fetch failed:", e))
			);
		});
		return;
	}

	// Running on the page.
	if (window.crossOriginIsolated) {
		return;
	}
	if (!window.isSecureContext) {
		console.warn("[coi-serviceworker] secure context required, not registering.");
		return;
	}
	if (!navigator.serviceWorker) {
		console.warn("[coi-serviceworker] no navigator.serviceWorker, not registering.");
		return;
	}

	const reloadedKey = "coiServiceWorkerReloaded";

	function maybeReload() {
		if (window.crossOriginIsolated) {
			return;
		}
		if (window.sessionStorage.getItem(reloadedKey)) {
			console.warn("[coi-serviceworker] still not isolated after reloading once, giving up.");
			return;
		}
		window.sessionStorage.setItem(reloadedKey, "1");
		window.location.reload();
	}

	navigator.serviceWorker
		.register(window.document.currentScript.src)
		.then(() => navigator.serviceWorker.ready)
		.then(maybeReload)
		.catch((err) => console.error("[coi-serviceworker] registration failed:", err));
})();
