---
name: workspace-layout
description: Use the BB CLI to arrange thread panes into columns and vertical stacks. Use when asked to split, tile, or rearrange the BB workspace.
---

# Workspace layout

On a bare invocation, ask “What layout would you like?” Offer **Two columns (Recommended)**, **Three columns**, and **Three columns, with two panes stacked in the last column**. Accept any layout in plain language or as the number of panes per column, from left to right. Use two single-pane columns when the user chooses the default. If they already gave the layout, use it directly.

Translate the request into pane counts per column. For example, three columns with two panes stacked in the last is `[1, 1, 2]`. A column contains at least one pane. BB supports up to eight panes in total. Ask for a smaller layout if the requested total exceeds that limit. Keep the current thread in the top-left by default and honor any placement the user specifies.

## Plan from the current panes

1. Identify the current thread, environment, and project with `bb status --json`. List candidate threads with `bb thread list --environment <environment-id> --json`, or use `--project <project-id>` if the thread has no environment. Honor named threads or IDs. Fill unspecified slots with distinct existing threads when the choice is clear. Ask which threads to use when the choices are ambiguous or there are too few candidates. Opening thread panes does not start agent runs.
2. Use the starting layout established by the user or the conversation. Pane positions and focus are local to each app window. If a missing detail affects placement or the eight-pane limit, ask for just that detail. Reuse panes already in position. Moving or closing an existing pane requires the BB app. Use computer use for those adjustments only at the user's request, and confirm before closing any extra pane view.

## Apply splits with the BB CLI

1. For each split, focus the known visible anchor with `bb thread open <anchor-id> --json`. Then use `bb thread open <target-id> --split <edge> --json` for a thread outside the current layout. `right` and `left` add panes beside the anchor. `down` and `top` add panes below or above it. BB focuses an already visible target instead of moving it. At eight panes, an edge open replaces the focused pane, so only add a split when the current count is below eight.
2. Starting with one pane, build the columns from left to right before stacking any column vertically. For `[1, 1, 2]`, focus A and open B with `--split right`, focus B and open C with `--split right`, then focus C and open D with `--split down`. For a taller stack, focus the last pane added in that column before each downward split.
3. Run the commands in order. Check each exit status and `delivered` count before issuing the next command. A positive count confirms delivery to connected clients. Actual pane placement can be confirmed in the app or by the user. If delivery fails or the layout is in doubt, confirm the resulting pane state before retrying. When you only have CLI delivery, report it as such.

Use the documented commands in `bb guide thread-inspection` if CLI behavior differs by version.
