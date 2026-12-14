import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    globals: true,
    environment: "node",
    setupFiles: ["./src/__tests__/setup.ts"],
    exclude: [
      "**/node_modules/**",
      "**/dist/**",
      "**/e2e/**",
      "**/*.e2e.test.ts",
      "**/integration/**", // Exclude integration tests from unit tests
      "tests/contracts/**", // Exclude Foundry tests and v4-core dependencies
    ],
  },
});
