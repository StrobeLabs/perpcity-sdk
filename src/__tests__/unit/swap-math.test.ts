import { describe, expect, it } from "vitest";
import { mulDivRoundingUp } from "../../utils/swapMath";
import vectors from "../fixtures/swap-math-vectors.json";

describe("SwapMath.mulDivRoundingUp", () => {
  it("matches Solidity reference implementation", () => {
    vectors.forEach((v) => {
      const a = BigInt(v.a);
      const b = BigInt(v.b);
      const denominator = BigInt(v.denominator);
      const expected = BigInt(v.expected);

      const result = mulDivRoundingUp(a, b, denominator);
      expect(result).toBe(expected);
    });
  });
});
