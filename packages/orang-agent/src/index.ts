import dotenv from "dotenv";
import express from "express";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { createOrangRuntime, runOrangTurn } from "./createOrangRuntime.js";
import type { AgentRuntime } from "@elizaos/core";

const pkgRoot = path.join(path.dirname(fileURLToPath(import.meta.url)), "..");
dotenv.config({ path: path.join(pkgRoot, ".env") });
dotenv.config({ path: path.join(pkgRoot, ".env.local"), override: true });

const PORT = Number(process.env.PORT ?? 8765);
const REQUEST_TIMEOUT_MS = Number(process.env.REQUEST_TIMEOUT_MS ?? 120_000);

let runtimePromise: Promise<AgentRuntime> | null = null;

function getRuntime(): Promise<AgentRuntime> {
  if (!runtimePromise) {
    runtimePromise = createOrangRuntime();
  }
  return runtimePromise;
}

const app = express();
app.use(express.json({ limit: "512kb" }));

app.get("/", (req, res) => {
  const wantsJson = req.accepts(["html", "json"]) === "json";
  if (wantsJson) {
    res.json({
      service: "orang-agent",
      message: "This is an API for the Orang macOS app, not a website.",
      endpoints: {
        health: "GET /health",
        turn: "POST /turn (JSON body: { userText, context? })",
      },
    });
    return;
  }
  res.type("html").send(`<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Orang agent</title>
</head>
<body style="font-family: system-ui, sans-serif; max-width: 42rem; margin: 2rem auto; padding: 0 1rem; line-height: 1.5;">
  <h1>Orang agent</h1>
  <p>This URL is the <strong>local Eliza sidecar</strong> for the Orang Mac app. There is no web UI here.</p>
  <ul>
    <li><a href="/health"><code>GET /health</code></a> — liveness check</li>
    <li><code>POST /turn</code> — JSON <code>{"userText":"…","context":{}}</code> (use curl or the Mac app)</li>
  </ul>
  <p style="color:#555;font-size:0.9rem;">If Chrome shows a DevTools <code>.well-known</code> warning in the console, you can ignore it; it is unrelated to this server.</p>
</body>
</html>`);
});

app.get("/favicon.ico", (_req, res) => {
  res.status(204).end();
});

app.get("/health", (_req, res) => {
  res.json({ ok: true, service: "orang-agent" });
});

app.post("/turn", async (req, res) => {
  const body = req.body as {
    userText?: string;
    context?: Record<string, unknown>;
  };
  const userText = typeof body.userText === "string" ? body.userText.trim() : "";
  if (!userText) {
    res.status(400).json({ error: "userText required" });
    return;
  }
  try {
    const rt = await getRuntime();
    const result = await runOrangTurn(rt, userText, body.context);
    res.json(result);
  } catch (e) {
    const message = e instanceof Error ? e.message : String(e);
    res.status(500).json({ error: message });
  }
});

const server = app.listen(PORT, "127.0.0.1", () => {
  console.info(`[orang-agent] listening on http://127.0.0.1:${PORT}`);
});

server.setTimeout(REQUEST_TIMEOUT_MS);
server.requestTimeout = REQUEST_TIMEOUT_MS;
server.headersTimeout = REQUEST_TIMEOUT_MS + 1000;
