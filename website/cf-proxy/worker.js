const ORIGIN = "https://gofree-610197874560.asia-east1.run.app";

export default {
  async fetch(request) {
    if (request.method !== "GET" && request.method !== "HEAD") {
      return new Response("Method Not Allowed", { status: 405 });
    }
    const incomingUrl = new URL(request.url);
    const targetUrl = new URL(incomingUrl.pathname + incomingUrl.search, ORIGIN);
    const isStatic =
      /^\/(assets|images|videos)\//.test(incomingUrl.pathname) ||
      incomingUrl.pathname === "/favicon.png";

    const headers = new Headers();
    for (const key of [
      "accept",
      "accept-encoding",
      "range",
      "if-none-match",
      "if-modified-since",
    ]) {
      const val = request.headers.get(key);
      if (val) headers.set(key, val);
    }

    const upstream = await fetch(targetUrl.toString(), {
      method: request.method,
      headers,
      redirect: "follow",
      cf: isStatic
        ? { cacheEverything: true, cacheTtlByStatus: { "200-299": 86400, "404": 60 } }
        : { cacheEverything: false },
    });

    const respHeaders = new Headers(upstream.headers);
    respHeaders.set("X-Served-Via", "cloudflare-worker");
    return new Response(upstream.body, {
      status: upstream.status,
      statusText: upstream.statusText,
      headers: respHeaders,
    });
  },
};
