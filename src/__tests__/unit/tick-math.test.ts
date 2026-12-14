import { describe, expect, it } from "vitest";
import { getSqrtPriceAtTick } from "../../utils/tickMath";
import vectors from "../fixtures/tick-math-vectors.json";

describe("TickMath.getSqrtPriceAtTick", () => {
  it("matches Solidity reference implementation", () => {
    vectors.forEach((v) => {
      const tick = Number(v.tick);
      const expected = BigInt(v.expected);

      const result = getSqrtPriceAtTick(tick);
      expect(result).toBe(expected);
    });
  });
});
