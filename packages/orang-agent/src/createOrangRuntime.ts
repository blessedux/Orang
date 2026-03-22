import {
  AgentRuntime,
  InMemoryDatabaseAdapter,
  type JSONSchema,
  ModelType,
  type Plugin,
  stringToUuid,
} from "@elizaos/core";
import { openrouterPlugin } from "@elizaos/plugin-openrouter";
import { buildOrangCharacter } from "./orangCharacter.js";
import {
  normalizeTurnPayload,
  objectJsonSchema,
  turnResponseSchema,
  type TurnResponse,
} from "./turnSchema.js";

function resolvePlugins(): Plugin[] {
  if (!process.env.OPENROUTER_API_KEY?.trim()) {
    throw new Error(
      "Set OPENROUTER_API_KEY in packages/orang-agent/.env (see .env.example). OpenRouter is the supported LLM path for this package.",
    );
  }
  return [openrouterPlugin as Plugin];
}

export async function createOrangRuntime(): Promise<AgentRuntime> {
  const character = buildOrangCharacter();
  character.plugins = undefined;

  const adapter = new InMemoryDatabaseAdapter();
  await adapter.initialize();

  const runtime = new AgentRuntime({
    character,
    agentId: stringToUuid("orang-desktop-v1"),
    plugins: resolvePlugins(),
    adapter,
    logLevel: (process.env.LOG_LEVEL as "info" | "warn" | "error" | "debug") ?? "warn",
  });
  await runtime.initialize();
  return runtime;
}

function buildTurnPrompt(userText: string, context?: Record<string, unknown>): string {
  const ctx = context ? JSON.stringify(context) : "{}";
  return `User said (transcribed): ${userText}

Optional context JSON from the macOS host: ${ctx}

Return ONLY a JSON object matching this schema (no markdown, no code fences):
${JSON.stringify(objectJsonSchema)}

Rules:
- Prefer one primary action. You may include noop if only chatting.
- For "open my downloads" use open_path with path "~/Downloads" or full expanded path if known.
- For opening apps, use open_app with the human app name (e.g. "Safari").
- For timers, use set_timer with seconds.
- Set requires_confirmation true for destructive or broad file operations.
- assistantText must be short and speakable.`;
}

export async function runOrangTurn(
  runtime: AgentRuntime,
  userText: string,
  context?: Record<string, unknown>,
): Promise<TurnResponse> {
  const prompt = buildTurnPrompt(userText, context);
  const raw = await runtime.useModel(ModelType.OBJECT_SMALL, {
    prompt,
    temperature: 0.2,
    schema: objectJsonSchema as unknown as JSONSchema,
  });
  const obj =
    typeof raw === "string"
      ? (JSON.parse(raw) as unknown)
      : (raw as Record<string, unknown>);
  const parsed = turnResponseSchema.safeParse(normalizeTurnPayload(obj));
  if (!parsed.success) {
    return {
      schemaVersion: 1,
      traceId: crypto.randomUUID(),
      assistantText: "I could not parse that safely. Try rephrasing?",
      actions: [{ type: "noop" }],
    };
  }
  return {
    ...parsed.data,
    traceId: parsed.data.traceId ?? crypto.randomUUID(),
  };
}
