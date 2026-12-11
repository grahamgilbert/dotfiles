import { experimental_defineHostEntry } from "@get-bb/plugin-sdk/host";
import { experimental_execHostFileCallback } from "@get-bb/plugin-sdk/process";
import { titleContract } from "./contract.js";

const titleArguments = [
  "exec",
  "--ephemeral",
  "--ignore-user-config",
  "--skip-git-repo-check",
  "--sandbox", "read-only",
  "--model", "gpt-6-luna",
  "-c", "model_reasoning_effort=low",
  "-c", "approval_policy=never",
  "-c", "web_search=disabled",
  "--disable", "shell_tool",
  "--disable", "apps",
  "--color", "never",
  "-",
];

export default experimental_defineHostEntry({
  contract: titleContract,
  handlers: {
    async title({ prompt }, context) {
      const signal = AbortSignal.any([context.signal, context.lifecycle.signal]);
      signal.throwIfAborted();

      const title = await new Promise<string>((resolve, reject) => {
        const child = experimental_execHostFileCallback(
          "codex",
          titleArguments,
          { cwd: context.experimental_paths.tempDir, encoding: "utf8", maxBuffer: 128 * 1024, signal },
          (error, stdout) => {
            if (error) {
              reject(new Error(`Codex title request failed (${error.code ?? error.signal ?? "unknown error"}).`));
              return;
            }
            resolve(stdout.trim());
          },
        );
        // Use stdin so conversation text does not appear in process arguments.
        child.stdin?.on("error", () => child.kill());
        child.stdin?.end(prompt);
      });

      if (!title) throw new Error("Codex returned an empty title.");
      return { title };
    },
  },
});
