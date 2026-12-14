# Test Fixtures

This directory contains test vectors for `swapMath.ts` and `tickMath.ts`, generated from Uniswap v4-core Solidity as the reference implementation.

## Why These Exist

The TypeScript math functions in this SDK are ports of Uniswap v4's Solidity libraries. If they drift from the reference, positions could settle incorrectly on-chain. These test vectors check the TS implementations against the actual Solidity code to catch any differences.

## Fixtures

| File                               | Function Tested               | Solidity Reference                                    | Vectors |
| ---------------------------------- | ----------------------------- | ----------------------------------------------------- | ------- |
| `swap-math-vectors.json`           | `mulDivRoundingUp`            | `FullMath.mulDivRoundingUp`                           | 8       |
| `tick-math-vectors.json`           | `getSqrtPriceAtTick`          | `TickMath.getSqrtPriceAtTick`                         | 9       |
| `get-amount0-delta-vectors.json`   | `getAmount0Delta`             | `SqrtPriceMath.getAmount0Delta`                       | 8       |
| `get-amount1-delta-vectors.json`   | `getAmount1Delta`             | `SqrtPriceMath.getAmount1Delta`                       | 8       |
| `get-next-sqrt-price-vectors.json` | `getNextSqrtPriceFromAmount0` | `SqrtPriceMath.getNextSqrtPriceFromAmount0RoundingUp` | 8       |
| `compute-swap-step-vectors.json`   | `computeSwapStepToken0`       | `SwapMath.computeSwapStep` (zero-fee)                 | 8       |

**Total: 49 vectors**

## Format

Each vector is a JSON object with inputs and the expected output. All numbers are stored as decimal strings because JSON doesn't support bigint natively. The tests convert them back with `BigInt(str)`.

Example:

```json
{
  "sqrtPriceX96": "79228162514264337593543950336",
  "expected": "40"
}
```

## What's Covered

- Tick bounds: min/max for both Uniswap and Perp ranges, tick 0, ±1
- Rounding modes: both rounding up and rounding down
- Edge cases: zero liquidity, zero amounts, equal prices
- Price ordering: A<B and B<A
- Extreme values: min/max sqrt prices, large liquidity, tiny price moves
- Swap types: steps that reach the target vs steps that stop partway through

## Regenerating Vectors

When v4-core updates or you need to add more test cases:

```bash
cd tests/contracts
forge script GenerateVectors.s.sol:GenerateVectors
```

This calls the actual v4-core Solidity libraries and writes the results to JSON.
