// Worker que sirve los archivos del build Web del juego desde un bucket de Cloudflare R2.
// No necesita tocarse nunca: cada ejecución del workflow sube los archivos nuevos al bucket
// y este Worker simplemente los entrega con el "content-type" correcto.

const CONTENT_TYPES = {
	html: "text/html; charset=utf-8",
	js: "application/javascript",
	wasm: "application/wasm",
	pck: "application/octet-stream",
	png: "image/png",
	ico: "image/x-icon",
	json: "application/json",
};

export default {
	async fetch(request, env) {
		const url = new URL(request.url);
		let key = url.pathname.replace(/^\//, "");
		if (key === "") key = "index.html";

		const object = await env.GAME_BUCKET.get(key);
		if (!object) {
			return new Response("No encontrado: " + key, { status: 404 });
		}

		const ext = key.split(".").pop();
		const contentType = CONTENT_TYPES[ext] || "application/octet-stream";

		return new Response(object.body, {
			headers: {
				"content-type": contentType,
				"cache-control": "no-cache",
				// Godot necesita estos dos headers para poder usar SharedArrayBuffer
				// (soporte de hilos) al correr en el navegador.
				"cross-origin-opener-policy": "same-origin",
				"cross-origin-embedder-policy": "require-corp",
			},
		});
	},
};
