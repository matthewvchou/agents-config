/**
 * Pi statusline, a port of .claude/statusline.sh. Replaces the built-in footer with two lines:
 *   {Model} · {Thinking level} | {Folder} · {Branch} {✓ if nothing to commit, ✗ if not}
 *   [{bar}] {pct}% · {tokensUsed}/{contextWindow}
 */

import { basename } from "node:path";

import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";
import { truncateToWidth } from "@earendil-works/pi-tui";

const COLOR_MODEL = "\x1b[38;5;160m";
const COLOR_EFFORT = "\x1b[38;5;160m";
const COLOR_DIRECTORY = "\x1b[38;5;130m";
const COLOR_BRANCH = "\x1b[38;5;136m";
const COLOR_BAR = "\x1b[38;5;220m";
const COLOR_TOKENS = "\x1b[38;5;244m";
const COLOR_GIT_CLEAN = "\x1b[32m";
const COLOR_GIT_DIRTY = "\x1b[31m";
const RESET = "\x1b[0m";

const BAR_WIDTH = 20;
const BAR_FILLED = "█";
const BAR_EMPTY = "░";
const GIT_CLEAN_MARK = "✓";
const GIT_DIRTY_MARK = "✗";

export default function (pi: ExtensionAPI) {
	let isDirty = false;
	let requestRender = () => {};

	// Rendering is synchronous, so the git state is cached and refreshed on events.
	const refreshGitState = async (ctx: ExtensionContext) => {
		const result = await pi.exec("git", ["--no-optional-locks", "status", "--porcelain"], { cwd: ctx.cwd });
		isDirty = result.stdout.trim() !== "";
		requestRender();
	};

	pi.on("session_start", async (_event, ctx) => {
		if (ctx.mode !== "tui") return;

		ctx.ui.setFooter((tui, _theme, footerData) => {
			requestRender = () => tui.requestRender();
			return {
				dispose: footerData.onBranchChange(() => void refreshGitState(ctx)),
				invalidate() {},
				render(width: number): string[] {
					const firstLine = buildFirstLine(ctx, pi.getThinkingLevel(), footerData.getGitBranch(), isDirty);
					const lines = [firstLine, buildContextLine(ctx)].filter((line) => line !== "");
					return lines.map((line) => truncateToWidth(line, width));
				},
			};
		});
		await refreshGitState(ctx);
	});

	pi.on("tool_execution_end", async (_event, ctx) => refreshGitState(ctx));
	pi.on("agent_end", async (_event, ctx) => refreshGitState(ctx));
}

function buildFirstLine(ctx: ExtensionContext, thinkingLevel: string, branch: string | null, isDirty: boolean): string {
	const segments: string[] = [];

	if (ctx.model) {
		let modelPart = paint(COLOR_MODEL, ctx.model.name);
		if (ctx.model.reasoning) modelPart += ` · ${paint(COLOR_EFFORT, thinkingLevel)}`;
		segments.push(modelPart);
	}

	let directoryPart = paint(COLOR_DIRECTORY, basename(ctx.cwd));
	if (branch) {
		const mark = isDirty ? paint(COLOR_GIT_DIRTY, GIT_DIRTY_MARK) : paint(COLOR_GIT_CLEAN, GIT_CLEAN_MARK);
		directoryPart += ` · ${paint(COLOR_BRANCH, branch)} ${mark}`;
	}
	segments.push(directoryPart);

	return segments.join(" | ");
}

function buildContextLine(ctx: ExtensionContext): string {
	const usage = ctx.getContextUsage();
	if (!usage?.contextWindow) return "";

	// Token count is unknown right after compaction.
	const used = usage.tokens ?? 0;
	const percent = Math.min(100, Math.floor((used * 100) / usage.contextWindow));
	const filled = Math.floor((percent * BAR_WIDTH) / 100);
	const bar = BAR_FILLED.repeat(filled) + BAR_EMPTY.repeat(BAR_WIDTH - filled);

	const barPart = paint(COLOR_BAR, `[${bar}] ${percent}%`);
	const tokensPart = paint(COLOR_TOKENS, `${formatTokens(used)}/${formatTokens(usage.contextWindow)}`);
	return `${barPart} · ${tokensPart}`;
}

/** Formats a token count: 850, 60k, 1M, 1.5M. */
function formatTokens(count: number): string {
	if (count < 1000) return `${count}`;
	if (count < 1_000_000) return `${Math.floor(count / 1000)}k`;
	return `${Math.floor(count / 100_000) / 10}M`;
}

function paint(color: string, text: string): string {
	return `${color}${text}${RESET}`;
}
