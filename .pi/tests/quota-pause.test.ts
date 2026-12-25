import { afterEach, beforeEach, expect, mock, setSystemTime, test } from "bun:test";

const T0 = Date.UTC(2026, 10, 23, 10);
const MIN = 60_000;
let onSleep: () => void = () => {};

// Sleeping moves the clock forward instead of waiting.
mock.module("node:timers/promises", () => ({
	setTimeout: async (ms: number, _value: unknown, { signal }: { signal: AbortSignal }) => {
		onSleep();
		signal.throwIfAborted();
		setSystemTime(new Date(Date.now() + ms));
	},
}));
const { default: quotaPause } = await import("../agent/extensions/quota-pause/index");

beforeEach(() => {
	setSystemTime(new Date(T0));
	onSleep = () => {};
});
afterEach(() => {
	setSystemTime();
});

function runtime(provider: string, id: string) {
	const handlers = new Map<string, (event: any, ctx: any) => any>();
	let command: any;
	quotaPause({
		on: (name: string, handler: any) => handlers.set(name, handler),
		registerCommand: (_name: string, options: any) => (command = options),
	} as never);
	const turn = new AbortController();
	const statuses: (string | undefined)[] = [];
	const ctx = {
		model: { provider, id },
		signal: turn.signal,
		hasUI: true,
		ui: { setStatus: (_key: string, text?: string) => statuses.push(text), notify: () => {} },
	};
	const emit = (name: string, event: object = {}) => handlers.get(name)?.(event, ctx);
	return {
		ctx,
		emit,
		statuses,
		abort: () => turn.abort(),
		command: (args: string) => command.handler(args, ctx),
		respond: (headers: Record<string, string>, status = 200) => emit("after_provider_response", { status, headers }),
		/** Minutes the next model request is held back. */
		async held() {
			const start = Date.now();
			await emit("context");
			return (Date.now() - start) / MIN;
		},
		async fail(errorMessage: string) {
			const message = { role: "assistant", provider: ctx.model.provider, errorMessage };
			await emit("turn_end", { message, outcome: "error", toolResults: [], messageEntryId: "failed" });
			return emit("agent_before_settle", { outcome: "error", entries: [], continue: false });
		},
	};
}

const usage = (windows: Record<string, [used: number, resetMinutes: number]>, status = "allowed") => {
	const headers: Record<string, string> = {
		"anthropic-ratelimit-unified-status": status,
		"anthropic-ratelimit-unified-reset": String((T0 + 60 * MIN) / 1000),
	};
	for (const [name, [used, reset]] of Object.entries(windows)) {
		headers[`anthropic-ratelimit-unified-${name}-utilization`] = String(used);
		headers[`anthropic-ratelimit-unified-${name}-reset`] = String((T0 + reset * MIN) / 1000);
	}
	return headers;
};
const retry = { entries: [{ type: "context_edit", targetId: "failed", replacement: null }], continue: true };
const OPENAI_ERROR = 'OpenAI API error (429): {"code":"subscription_sharing_usage_limit_exceeded","message":"Usage limit reached."}';

test("Claude pauses at 97% until 10 minutes after the reset, once", async () => {
	const r = runtime("anthropic", "claude-opus-5-6");
	await r.respond(usage({ "5h": [0.96, 60], "7d": [0.5, 600] }));
	expect(await r.held()).toBe(0);
	await r.respond(usage({ "5h": [0.97, 60], "7d": [0.5, 600] }));
	expect(await r.held()).toBe(70);
	expect(r.statuses[0]).toContain("Claude 5-hour quota 97% used");
	expect(r.statuses.at(-1)).toBeUndefined();
	expect(await r.held()).toBe(0);
});

test("Claude waits for the last full window, including a model's own", async () => {
	const r = runtime("anthropic", "claude-fable-5-2");
	await r.respond(usage({ "5h": [0.98, 60], "7d": [0.5, 900], "7d_oi": [0.99, 600] }));
	r.ctx.model = { provider: "anthropic", id: "claude-opus-5-6" };
	expect(await r.held()).toBe(0);
	r.ctx.model = { provider: "anthropic", id: "claude-fable-5-2" };
	expect(await r.held()).toBe(610);
});

test("a rejected Claude request is repeated after the reset", async () => {
	const r = runtime("anthropic", "claude-opus-5-6");
	await r.respond(usage({}, "rejected"), 429);
	expect(await r.fail("429 rate_limit_error")).toEqual(retry);
	expect(await r.held()).toBe(70);
});

test("a burst 429 with quota left neither pauses nor repeats", async () => {
	const r = runtime("anthropic", "claude-opus-5-6");
	await r.respond(usage({ "5h": [0.4, 60] }), 429);
	expect(await r.fail("429 rate_limit_error")).toBeUndefined();
	expect(await r.held()).toBe(0);
});

test("OpenAI is retried every 10 minutes while the limit holds", async () => {
	const r = runtime("openai", "gpt-6.3-astra");
	for (let attempt = 0; attempt < 3; attempt++) {
		expect(await r.fail(OPENAI_ERROR)).toEqual(retry);
		expect(await r.held()).toBe(10);
	}
	expect(await r.held()).toBe(0);
});

test("other OpenAI errors end the run", async () => {
	const r = runtime("openai", "gpt-6.3-astra");
	for (const error of ["500 server error", OPENAI_ERROR.replace("sharing_", "sharing_workplace_individual_")]) {
		expect(await r.fail(error)).toBeUndefined();
		expect(await r.held()).toBe(0);
	}
});

test("off releases a waiting request and stops later pauses until on", async () => {
	const r = runtime("anthropic", "claude-opus-5-6");
	const full = usage({ "7d": [1, 6000] });
	await r.respond(full);
	onSleep = () => void r.command("off");
	expect(await r.held()).toBe(0);
	onSleep = () => {};
	await r.respond(full);
	expect(await r.held()).toBe(0);
	await r.command("on");
	await r.respond(full);
	expect(await r.held()).toBe(6010);
});

test("Escape ends the wait and the next prompt pauses again", async () => {
	const r = runtime("anthropic", "claude-opus-5-6");
	await r.respond(usage({ "5h": [1, 60] }));
	onSleep = r.abort;
	expect(await r.held()).toBe(0);
	onSleep = () => {};
	r.ctx.signal = new AbortController().signal;
	expect(await r.held()).toBe(70);
});
