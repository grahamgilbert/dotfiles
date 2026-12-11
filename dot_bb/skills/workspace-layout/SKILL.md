---
name: workspace-layout
description: Arrange BB thread panes into side-by-side columns with optional vertical stacks. Use when asked to split, tile, or rearrange the BB workspace.
---

# Workspace layout

On a bare invocation, ask “What layout would you like?” Offer **Two columns (Recommended)**, **Three columns**, and **Three columns, with two panes stacked in the last column**. Accept any layout in plain language or as the number of panes per column, from left to right. Use two single-pane columns when the user chooses the default. If they already gave the layout, use it directly.

Translate the request into pane counts per column. For example, three columns with two panes stacked in the last is `[1, 1, 2]`. A column contains at least one pane. BB supports up to eight panes in total. Ask for a smaller layout if the requested total exceeds that limit. Keep the current thread in the top-left by default and honor any placement the user specifies.

## Apply the layout

1. Identify the current thread and workspace with `bb status --json`. Use `bb thread list --environment "$BB_ENVIRONMENT_ID" --json` for available threads in that workspace. Honor named threads or IDs. Fill unspecified slots with distinct threads from the current workspace if the choice is unambiguous. Otherwise ask which threads to place, including where they should go if ordering matters. If there are too few threads, offer to use existing threads from the project or have the user open more threads. A split needs a thread ID. A layout request alone does not start agent runs.
2. Inspect the current BB window when computer use is available. Reuse any panes already in position. For a workspace with other open panes, preserve their contents and plan around them. If extra panes would need to be closed to achieve the requested layout, ask before closing their views. Closing a pane is separate from archiving or deleting its thread. If the current layout cannot be inspected and is material to the changes, ask the user what is currently open.
3. Use `bb thread open <thread-id> --json` to focus a thread already visible. While its pane is focused, open a thread that is not already visible with `bb thread open <new-thread-id> --split right --json` to make a column or `--split down` to add a pane below. Opening an already visible thread focuses it without duplicating or moving it. To move an existing pane, use the BB UI when available or close only its pane view and reopen its thread at the intended edge. Preserve open work. At eight panes BB replaces the focused pane on another edge open, so check the count before splitting.
4. Starting from one pane, build the top row left to right by splitting right from each new column. Then focus the top pane of each stacked column and split down. For more than two panes in a column, focus the most recently added pane there before the next downward split. For `[1, 1, 2]`, open B to the right of A, C to the right of B, and D down from C. Verify focus between operations if the client changes it unexpectedly.
5. Check each command for errors and look for a positive `delivered` count, which means the request reached connected clients. Verify the pane count and placement in the intended BB window when possible. If you can only verify delivery, report that accurately. On failure, inspect the current layout before retrying so a partial run does not add extra panes. If a UI-only adjustment is blocked, tell the user which pane adjustment remains.

Use the documented commands in `bb guide thread-inspection` if CLI behavior differs by version.
