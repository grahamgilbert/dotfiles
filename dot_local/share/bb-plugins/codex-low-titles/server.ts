import type { BbPluginApi } from "@get-bb/plugin-sdk";
import { titleContract } from "./contract.js";

export default function registerTitleService(bb: BbPluginApi) {
  const host = bb.hosts.experimental_client({ contract: titleContract });

  bb.experimental_aiServices.register({
    id: "codex-low",
    displayName: "Codex (Low reasoning)",
    async complete(prompt, { signal }) {
      // BB 0.52 sends titles and commit messages through the same text callback.
      if (!prompt.startsWith("You create concise titles for coding tasks.\n")) {
        throw new Error("This service only generates thread titles.");
      }

      const { primaryHostId } = await bb.sdk.system.config();
      if (!primaryHostId) throw new Error("No primary machine is connected.");

      const { title } = await host.call("title", { prompt }, { hostId: primaryHostId, signal });
      return title;
    },
  });
}
