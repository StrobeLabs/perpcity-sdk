import { describe, expect, it } from "vitest";
import { computeSwapStepToken0 } from "../../utils/swapMath";
import vectors from "../fixtures/compute-swap-step-vectors.json";

describe("SwapMath.computeSwapStepToken0", () => {
  it("matches Solidity reference implementation", () => {
    vectors.forEach((v) => {
      const sqrtPriceCurrentX96 = BigInt(v.sqrtPriceCurrentX96);
      const sqrtPriceTargetX96 = BigInt(v.sqrtPriceTargetX96);
      const liquidity = BigInt(v.liquidity);
      const remainingToken0 = BigInt(v.remainingToken0);
      const exactOutput = v.exactOutput === "true";
      const expectedSqrtPriceNextX96 = BigInt(v.expectedSqrtPriceNextX96);
      const expectedAmount0 = BigInt(v.expectedAmount0);
      const expectedAmount1 = BigInt(v.expectedAmount1);

      const result = computeSwapStepToken0({
        sqrtPriceCurrentX96,
        sqrtPriceTargetX96,
        liquidity,
        remainingToken0,
        exactOutput,
      });

      expect(result.sqrtPriceNextX96).toBe(expectedSqrtPriceNextX96);
      expect(result.amount0).toBe(expectedAmount0);
      expect(result.amount1).toBe(expectedAmount1);
    });
  });
});
