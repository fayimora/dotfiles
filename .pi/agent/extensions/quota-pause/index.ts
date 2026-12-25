import { setTimeout as sleep } from "node:timers/promises";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const THRESHOLD = 0.97;
const DELAY_MS = 10 * 60_000;
// Short sleeps, because timers stop while the computer is suspended.
const TICK_MS = 30_000;
const OPENAI_LIMIT = "subscription_sharing_usage_limit_exceeded";

type Hold = { reason: string; until: number; rejected: boolean };

/** Reads the usage Anthropic reports with every response to a Claude subscription login. */
function anthropicHold(headers: Record<string, string>, now: number): Hold | undefined {
	const header = (name: string) => headers[`anthropic-ratelimit-unified-${name}`];
	const holds: Hold[] = [];
	const add = (reason: string, reset: string | undefined, rejected: boolean) => {
		const until = Number(reset) * 1000 + DELAY_MS;
		if (until > now) holds.push({ reason, until, rejected });
	};
	// A 429 can also be a short burst limit. Only "rejected" means the quota is used up.
	const rejected = header("status") === "rejected";
	if (rejected) add("Claude limit reached", header("reset"), true);
	for (const [name, value] of Object.entries(headers)) {
		const window = /^anthropic-ratelimit-unified-(.+)-utilization$/.exec(name)?.[1];
		if (!window || !(Number(value) >= THRESHOLD)) continue;
		const label = window === "5h" ? "5-hour" : window === "7d" ? "weekly" : "model";
		add(`Claude ${label} quota ${Math.round(Number(value) * 100)}% used`, header(`${window}-reset`), rejected);
	}
	return holds.sort((a, b) => b.until - a.until)[0];
}

export default function quotaPause(pi: ExtensionAPI): void {
	const holds = new Map<string, Hold>();
	let enabled = true;
	let skip = new AbortController();
	let failedEntryId: string | undefined;

	pi.on("after_provider_response", (event, ctx) => {
		const hold = anthropicHold(event.headers, Date.now());
		if (enabled && hold && ctx.model?.provider === "anthropic") holds.set(ctx.model.id, hold);
	});

	// Runs before every model request, including the ones that follow tool calls.
	pi.on("context", async (_event, ctx) => {
		const model = ctx.model?.id;
		const hold = model && holds.get(model);
		if (!hold) return;
		const signal = AbortSignal.any([skip.signal, ...(ctx.signal ? [ctx.signal] : [])]);
		const time = new Date(hold.until).toLocaleString([], { dateStyle: "medium", timeStyle: "short" });
		if (ctx.hasUI) ctx.ui.setStatus("quota-pause", `⏸ ${hold.reason} · resumes ${time} · /quota-pause off to skip`);
		try {
			while (Date.now() < hold.until) await sleep(Math.min(TICK_MS, hold.until - Date.now()), undefined, { signal });
			holds.delete(model);
		} catch {
			// Escape aborted the turn, or /quota-pause off released it.
		} finally {
			if (ctx.hasUI) ctx.ui.setStatus("quota-pause", undefined);
		}
	});

	pi.on("turn_start", () => {
		failedEntryId = undefined;
	});
	pi.on("turn_end", (event, ctx) => {
		const { message } = event;
		if (!enabled || !ctx.model || event.outcome !== "error" || message.role !== "assistant" || event.toolResults.length > 0) return;
		// OpenAI gives neither usage nor a reset time, so try again every 10 minutes.
		if (message.provider === "openai" && message.errorMessage?.includes(OPENAI_LIMIT)) {
			holds.set(ctx.model.id, { reason: "ChatGPT limit reached", until: Date.now() + DELAY_MS, rejected: true });
		}
		if (holds.get(ctx.model.id)?.rejected) failedEntryId = event.messageEntryId;
	});

	// Repeat the rejected request instead of ending the run. The context hook above does the waiting.
	pi.on("agent_before_settle", (event) => {
		const targetId = failedEntryId;
		failedEntryId = undefined;
		if (!enabled || !targetId || event.outcome !== "error") return;
		return { entries: [...event.entries, { type: "context_edit", targetId, replacement: null }], continue: true };
	});

	pi.on("session_shutdown", () => skip.abort());

	pi.registerCommand("quota-pause", {
		description: "Show the quota pause, or turn it on/off for this session",
		async handler(args, ctx) {
			const action = args.trim();
			if (action === "off") {
				enabled = false;
				holds.clear();
				skip.abort();
			} else if (action === "on") {
				enabled = true;
				skip = new AbortController();
			} else if (action) {
				ctx.ui.notify("Usage: /quota-pause [on|off]", "warning");
				return;
			}
			const hold = ctx.model && holds.get(ctx.model.id);
			ctx.ui.notify(`Quota pause is ${enabled ? "on" : "off"}.${hold ? ` ${hold.reason}.` : ""}`, "info");
		},
	});
}
