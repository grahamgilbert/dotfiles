import { defineRpcContract } from "@get-bb/plugin-sdk";
import { z } from "zod";

export const titleContract = defineRpcContract({
  title: {
    input: z.object({ prompt: z.string().min(1).max(16_384) }).strict(),
    output: z.object({ title: z.string().min(1) }).strict(),
  },
});
