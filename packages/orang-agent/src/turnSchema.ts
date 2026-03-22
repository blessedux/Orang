import { z } from "zod";

const actionSchema = z.discriminatedUnion("type", [
  z.object({ type: z.literal("noop") }),
  z.object({
    type: z.literal("open_path"),
    path: z.string(),
    requires_confirmation: z.boolean().optional(),
  }),
  z.object({
    type: z.literal("open_app"),
    appName: z.string(),
    requires_confirmation: z.boolean().optional(),
  }),
  z.object({
    type: z.literal("set_timer"),
    seconds: z.number().int().min(1).max(86400),
    label: z.string().optional(),
    requires_confirmation: z.boolean().optional(),
  }),
  z.object({
    type: z.literal("ask_confirm"),
    message: z.string(),
  }),
]);

export const turnResponseSchema = z.object({
  schemaVersion: z.literal(1),
  traceId: z.string().optional(),
  assistantText: z.string(),
  actions: z.array(actionSchema),
});

export type TurnResponse = z.infer<typeof turnResponseSchema>;
export type OrangAction = z.infer<typeof actionSchema>;

/** Coerce common LLM output quirks before Zod (fenced JSON, snake_case keys). */
export function normalizeTurnPayload(raw: unknown): unknown {
  let v: unknown = raw;
  if (typeof v === "string") {
    let s = v.trim();
    const fence = s.match(/```(?:json)?\s*([\s\S]*?)```/);
    if (fence) s = fence[1]?.trim() ?? s;
    try {
      v = JSON.parse(s) as unknown;
    } catch {
      return raw;
    }
  }
  if (!v || typeof v !== "object" || Array.isArray(v)) return v;
  const o = v as Record<string, unknown>;
  const schemaVersion =
    typeof o.schemaVersion === "number"
      ? o.schemaVersion
      : typeof o.schema_version === "number"
        ? o.schema_version
        : undefined;
  const assistantText =
    typeof o.assistantText === "string"
      ? o.assistantText
      : typeof o.assistant_text === "string"
        ? o.assistant_text
        : undefined;
  const traceId =
    typeof o.traceId === "string"
      ? o.traceId
      : typeof o.trace_id === "string"
        ? o.trace_id
        : undefined;
  const actions = Array.isArray(o.actions) ? o.actions : undefined;
  if (schemaVersion === undefined || assistantText === undefined || actions === undefined) {
    return v;
  }
  return {
    schemaVersion,
    assistantText,
    traceId,
    actions: actions.map(normalizeActionPayload),
  };
}

function normalizeActionPayload(raw: unknown): unknown {
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return raw;
  const a = raw as Record<string, unknown>;
  const type = typeof a.type === "string" ? a.type : undefined;
  if (!type) return raw;
  const requires_confirmation =
    typeof a.requires_confirmation === "boolean"
      ? a.requires_confirmation
      : typeof a.requiresConfirmation === "boolean"
        ? a.requiresConfirmation
        : undefined;
  const base = { type, requires_confirmation };
  switch (type) {
    case "open_path": {
      const p =
        typeof a.path === "string" ? a.path : typeof a.path === "number" ? String(a.path) : "";
      if (!p) return { type: "noop" };
      return { ...base, path: p };
    }
    case "open_app": {
      const name =
        typeof a.appName === "string"
          ? a.appName
          : typeof a.app_name === "string"
            ? a.app_name
            : "";
      if (!name) return { type: "noop" };
      return { ...base, appName: name };
    }
    case "set_timer": {
      const sec = typeof a.seconds === "number" ? a.seconds : Number(a.seconds);
      if (!Number.isFinite(sec) || sec < 1) return { type: "noop" };
      return {
        ...base,
        seconds: Math.floor(sec),
        label: typeof a.label === "string" ? a.label : undefined,
      };
    }
    case "ask_confirm":
      return {
        type,
        message:
          typeof a.message === "string"
            ? a.message
            : typeof a.message_text === "string"
              ? a.message_text
              : "",
      };
    default:
      return { type: "noop" };
  }
}

export const objectJsonSchema = {
  type: "object",
  additionalProperties: false,
  required: ["schemaVersion", "assistantText", "actions"],
  properties: {
    schemaVersion: { type: "integer", enum: [1] },
    traceId: { type: "string" },
    assistantText: { type: "string" },
    actions: {
      type: "array",
      items: {
        oneOf: [
          {
            type: "object",
            additionalProperties: false,
            required: ["type"],
            properties: { type: { const: "noop" } },
          },
          {
            type: "object",
            additionalProperties: false,
            required: ["type", "path"],
            properties: {
              type: { const: "open_path" },
              path: { type: "string" },
              requires_confirmation: { type: "boolean" },
            },
          },
          {
            type: "object",
            additionalProperties: false,
            required: ["type", "appName"],
            properties: {
              type: { const: "open_app" },
              appName: { type: "string" },
              requires_confirmation: { type: "boolean" },
            },
          },
          {
            type: "object",
            additionalProperties: false,
            required: ["type", "seconds"],
            properties: {
              type: { const: "set_timer" },
              seconds: { type: "integer", minimum: 1, maximum: 86400 },
              label: { type: "string" },
              requires_confirmation: { type: "boolean" },
            },
          },
          {
            type: "object",
            additionalProperties: false,
            required: ["type", "message"],
            properties: {
              type: { const: "ask_confirm" },
              message: { type: "string" },
            },
          },
        ],
      },
    },
  },
} as const;
