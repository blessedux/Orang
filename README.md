# Orang

**Orang** is a macOS-native AI assistant: a small animated companion on the desktop that listens, reasons with an LLM, and drives real system actions (files, apps, timers, and more) through structured intents. The experience is meant to feel **alive**—voice-first, visually expressive, and respectful of permissions—not another generic chat window.

Full product intent, user flows, and phased roadmap live in [docs/technical-spec.md](./docs/technical-spec.md).

---

## What we’re building

- **Embodied assistant** — SwiftUI + SpriteKit menu bar app and floating panel; ElizaOS-powered sidecar for intent and planning.
- **Useful on the machine** — Actions are validated and executed locally via macOS APIs; responses follow [contracts/orang-actions.schema.json](./contracts/orang-actions.schema.json).
- **Trust and clarity** — Microphone, accessibility, and automation only with explicit consent; confirmation where it matters.

Roadmap in the spec is staged (MVP → file/calendar depth → proactive behavior and plugins). This repo tracks the **core app + agent**; SaaS pieces (accounts, metering, billing) will sit alongside as we ship.

---

## Business model (SaaS)

Orang is offered as **software plus managed AI**:

- **We manage LLM access** — Users do not supply provider API keys in the shipped product; usage goes through Orang’s infrastructure so costs, safety rails, and model choices stay consistent.
- **Free tier** — Each account gets a **limited allowance of included tokens** so people can try the product end-to-end without paying.
- **Paid plan** — **USD 30 per month (flat)** for ongoing access beyond the free allowance (exact limits and overage rules will be documented in-product as billing ships).

Local development may still use developer-owned keys (e.g. OpenRouter/Ollama) only to run and test the stack before the hosted path is wired in.

---

## Repository layout

| Path | Role |
|------|------|
| [apps/orang-macos](./apps/orang-macos) | Swift Package: menu bar + floating panel, bridge to the agent. |
| [packages/orang-agent](./packages/orang-agent) | `POST /turn` HTTP API: Eliza `AgentRuntime`, in-memory DB, OpenRouter plugin. |
| [contracts/orang-actions.schema.json](./contracts/orang-actions.schema.json) | JSON Schema for agent action payloads. |
| [docs/technical-spec.md](./docs/technical-spec.md) | Product goals, flows, architecture, and phased plan. |

---

## Local development

For **contributors** running everything on a machine (not the production SaaS):

**Prerequisites**

- macOS 14+ with Xcode / Swift toolchain (`Package.swift` in Xcode, or `swift build` in `apps/orang-macos`).
- Node.js 20+.

**Agent (Eliza sidecar)**

```bash
cp packages/orang-agent/.env.example packages/orang-agent/.env
# For local dev: set OPENROUTER_API_KEY (optional `.env.local` overrides `.env`)
./scripts/dev.sh
```

`dev.sh` starts the agent in watch mode (default URL in script output). Alternatively, from the repo root:

```bash
npm run agent:dev
```

For a production-style agent process: `npm run agent:build` then `npm run agent:start`.

**Smoke test** (with the agent already running on the default URL):

```bash
npm run agent:smoke
```

Optional: `ORANG_AGENT_URL=http://127.0.0.1:8766 npm run agent:smoke`.

**Mac app**

From `apps/orang-macos`:

```bash
swift run Orang
```

Grant microphone and speech recognition when prompted. Use the menu bar item to toggle the Eliza bridge, agent URL, and passive “frontmost app” context.

If the agent is not running or keys are missing, the app falls back to a small hardcoded parser (Downloads, basic `open <app>`, timers).

---

## Bundling and distribution

```bash
chmod +x scripts/bundle-agent.sh
./scripts/bundle-agent.sh
```

Add the generated `apps/orang-macos/BundledAgent` folder to your Xcode app target resources and launch `node` against `dist/index.js`, or run the agent as a separate Login Item.

**Signing and notarization** — Start from [entitlements/Orang.entitlements](./entitlements/Orang.entitlements). App Sandbox tradeoffs apply for local automation and broad file access; follow Apple’s codesign and notarization workflow for release builds.

---

## Privacy and telemetry

The **macOS app** logs to the unified logging subsystem (`local.orang.desktop`) via `OrangLogger`; it does not ship those logs to us by default. The **hosted SaaS** (accounts, token metering, and billing) will use whatever minimal server-side logging and analytics are required to run the service; we will document that clearly next to the product policies as those endpoints go live.
