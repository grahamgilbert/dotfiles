#!/bin/sh
set -eu

config_file="$HOME/.codex/config.toml"
mkdir -p "$(dirname "$config_file")"

python3 - "$config_file" <<'PY'
import os
import re
import sys
import tempfile
import tomllib
from pathlib import Path

settings = '''\
sandbox_mode = "workspace-write"
approval_policy = "on-request"
approvals_reviewer = "auto_review"
web_search = "live"

[features]
js_repl = false
memories = true

[memories]
generate_memories = true
use_memories = true

[sandbox_workspace_write]
network_access = true

[desktop]
conversationDetailMode = "STEPS_PROSE"
ambient-suggestions-enabled = true
followUpQueueMode = "steer"
mac-menu-bar-enabled = false
show-context-window-usage = true
open-link-in-target-preference = "external-browser"
open-local-url-in-target-preference = "external-browser"
browser-show-full-url = true
git-branch-prefix = ""

[apps.connector_76869538009648d5b282a4bb21c3d157.tools."github.create_pull_request"]
approval_mode = "approve"
'''

plugins = {
    "openai-bundled": (
        "codex-app-tools", "browser", "visualize", "computer-use", "chrome",
        "unified-computer-use",
    ),
    "openai-primary-runtime": (
        "documents", "pdf", "spreadsheets", "presentations", "template-creator",
    ),
}
for marketplace, names in plugins.items():
    for name in names:
        settings += f'\n[plugins."{name}@{marketplace}"]\nenabled = true\n'

config_path = Path(sys.argv[1]).expanduser()
text = config_path.read_text(encoding="utf-8") if config_path.exists() else ""
tomllib.loads(text)
tomllib.loads(settings)

table_re = re.compile(r'^\s*(\[[^\n]+\])\s*(?:#.*)?$')
key_re = re.compile(r'^\s*([A-Za-z0-9_-]+)\s*=')


def table_path(header):
    node = tomllib.loads(header)
    path = []
    while isinstance(node, dict) and node:
        key, node = next(iter(node.items()))
        path.append(key)
    return tuple(path) if isinstance(node, dict) else None


def sections(content):
    result = [((), [])]
    for line in content.splitlines(keepends=True):
        table = table_re.match(line)
        if table:
            try:
                path = table_path(table.group(1))
            except tomllib.TOMLDecodeError:
                pass
            else:
                result.append((path, [line]))
                continue
        result[-1][1].append(line)
    return result


def update_section(table, target, desired_lines):
    desired = {}
    for line in desired_lines:
        match = key_re.match(line)
        if match:
            desired[match.group(1)] = line
    updated = []
    for line in target:
        match = key_re.match(line)
        key = match.group(1) if match else None
        if not table and key in {"commit_attribution", "model", "model_reasoning_effort"}:
            continue
        updated.append(desired.pop(key, line))
    if updated and not updated[-1].endswith("\n"):
        updated[-1] += "\n"
    while updated and not updated[-1].strip():
        updated.pop()
    updated.extend(desired.values())
    return updated


# TOML permits different spellings of the same table name. Match by parsed path
# and keep the original headers and order, including repeated array tables.
desired_sections = dict(sections(settings))
updated_sections = []
for table, lines in sections(text):
    desired_lines = desired_sections.pop(table, None)
    if desired_lines is not None:
        lines = update_section(table, lines, desired_lines)
    updated_sections.append(lines)

updated_sections.extend(desired_sections.values())
new_text = "\n".join("".join(lines).rstrip("\n") for lines in updated_sections) + "\n"
tomllib.loads(new_text)
if new_text != text:
    descriptor, temporary = tempfile.mkstemp(dir=config_path.parent, prefix="config.", suffix=".tmp")
    try:
        with os.fdopen(descriptor, "w", encoding="utf-8") as output:
            output.write(new_text)
        os.replace(temporary, config_path)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)
PY
