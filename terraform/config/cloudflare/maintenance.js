const PAGE = `<!doctype html>
<html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Back soon</title>
<style>body{font-family:system-ui,sans-serif;display:grid;place-items:center;min-height:100vh;margin:0;background:#111;color:#eee;text-align:center}</style>
</head><body><div><h1>Photos are offline for a bit</h1><p>The server is down for maintenance. Please try again later.</p></div></body></html>`;

const DOWN = new Set([502, 503, 504, 530]);

export default {
  async fetch(request) {
    try {
      const resp = await fetch(request);
      if (!DOWN.has(resp.status)) return resp;
    } catch (_) { /* network error: fall through */ }
    return new Response(PAGE, {
      status: 503,
      headers: { "content-type": "text/html; charset=utf-8", "retry-after": "600", "cache-control": "no-store" },
    });
  },
};
