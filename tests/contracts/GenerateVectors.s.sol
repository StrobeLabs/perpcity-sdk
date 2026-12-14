// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {FullMath} from "lib/v4-core/src/libraries/FullMath.sol";
import {TickMath} from "lib/v4-core/src/libraries/TickMath.sol";
import {SqrtPriceMath} from "lib/v4-core/src/libraries/SqrtPriceMath.sol";
import {SwapMath} from "lib/v4-core/src/libraries/SwapMath.sol";

contract GenerateVectors is Script {
    int24 constant UNI_MIN_TICK = -887272;
    int24 constant UNI_MAX_TICK = 887272;
    int24 constant PERP_MIN_TICK = -138180;
    int24 constant PERP_MAX_TICK = 138180;

    function int24ToString(int24 value) internal pure returns (string memory) {
        if (value >= 0) {
            return vm.toString(uint256(int256(value)));
        } else {
            return string.concat("-", vm.toString(uint256(int256(-value))));
        }
    }

    function buildMulDivVector(uint256 a, uint256 b, uint256 denominator) internal pure returns (string memory) {
        uint256 expected = FullMath.mulDivRoundingUp(a, b, denominator);
        string memory obj = '{"a":"';
        obj = string.concat(obj, vm.toString(a), '","b":"');
        obj = string.concat(obj, vm.toString(b), '","denominator":"');
        obj = string.concat(obj, vm.toString(denominator), '","expected":"');
        obj = string.concat(obj, vm.toString(expected), '"}');
        return obj;
    }

    function buildTickMathVector(int24 tick) internal pure returns (string memory) {
        uint160 expected = TickMath.getSqrtPriceAtTick(tick);
        string memory obj = '{"tick":"';
        obj = string.concat(obj, int24ToString(tick), '","expected":"');
        obj = string.concat(obj, vm.toString(expected), '"}');
        return obj;
    }

    function buildAmount0DeltaVector(uint160 sqrtPriceA, uint160 sqrtPriceB, uint128 liquidity, bool roundUp)
        internal
        pure
        returns (string memory)
    {
        uint256 expected = SqrtPriceMath.getAmount0Delta(sqrtPriceA, sqrtPriceB, liquidity, roundUp);
        string memory obj = '{"sqrtPriceAX96":"';
        obj = string.concat(obj, vm.toString(sqrtPriceA), '","sqrtPriceBX96":"');
        obj = string.concat(obj, vm.toString(sqrtPriceB), '","liquidity":"');
        obj = string.concat(obj, vm.toString(liquidity), '","roundUp":"');
        obj = string.concat(obj, roundUp ? "true" : "false", '","expected":"');
        obj = string.concat(obj, vm.toString(expected), '"}');
        return obj;
    }

    function buildAmount1DeltaVector(uint160 sqrtPriceA, uint160 sqrtPriceB, uint128 liquidity, bool roundUp)
        internal
        pure
        returns (string memory)
    {
        uint256 expected = SqrtPriceMath.getAmount1Delta(sqrtPriceA, sqrtPriceB, liquidity, roundUp);
        string memory obj = '{"sqrtPriceAX96":"';
        obj = string.concat(obj, vm.toString(sqrtPriceA), '","sqrtPriceBX96":"');
        obj = string.concat(obj, vm.toString(sqrtPriceB), '","liquidity":"');
        obj = string.concat(obj, vm.toString(liquidity), '","roundUp":"');
        obj = string.concat(obj, roundUp ? "true" : "false", '","expected":"');
        obj = string.concat(obj, vm.toString(expected), '"}');
        return obj;
    }

    function buildNextSqrtPriceVector(uint160 sqrtPrice, uint128 liquidity, uint256 amount0, bool add)
        internal
        pure
        returns (string memory)
    {
        uint160 expected = SqrtPriceMath.getNextSqrtPriceFromAmount0RoundingUp(sqrtPrice, liquidity, amount0, add);
        string memory obj = '{"sqrtPriceX96":"';
        obj = string.concat(obj, vm.toString(sqrtPrice), '","liquidity":"');
        obj = string.concat(obj, vm.toString(liquidity), '","amount0":"');
        obj = string.concat(obj, vm.toString(amount0), '","add":"');
        obj = string.concat(obj, add ? "true" : "false", '","expected":"');
        obj = string.concat(obj, vm.toString(expected), '"}');
        return obj;
    }

    function buildComputeSwapStepVector(
        uint160 sqrtPriceCurrent,
        uint160 sqrtPriceTarget,
        uint128 liquidity,
        uint256 remainingToken0,
        bool exactOutput
    ) internal pure returns (string memory) {
        bool zeroForOne = sqrtPriceCurrent >= sqrtPriceTarget;
        int256 amountRemaining;

        if (exactOutput) {
            amountRemaining = int256(remainingToken0);
        } else {
            amountRemaining = -int256(remainingToken0);
        }

        (uint160 sqrtPriceNext, uint256 amountIn, uint256 amountOut,) =
            SwapMath.computeSwapStep(sqrtPriceCurrent, sqrtPriceTarget, liquidity, amountRemaining, 0);

        uint256 amount0;
        uint256 amount1;
        if (zeroForOne) {
            amount0 = amountIn;
            amount1 = amountOut;
        } else {
            amount0 = amountOut;
            amount1 = amountIn;
        }

        string memory obj = '{"sqrtPriceCurrentX96":"';
        obj = string.concat(obj, vm.toString(sqrtPriceCurrent), '","sqrtPriceTargetX96":"');
        obj = string.concat(obj, vm.toString(sqrtPriceTarget), '","liquidity":"');
        obj = string.concat(obj, vm.toString(liquidity), '","remainingToken0":"');
        obj = string.concat(obj, vm.toString(remainingToken0));
        obj = string.concat(obj, '","exactOutput":"');
        obj = string.concat(obj, exactOutput ? "true" : "false", '","expectedSqrtPriceNextX96":"');
        obj = string.concat(obj, vm.toString(sqrtPriceNext), '","expectedAmount0":"');
        obj = string.concat(obj, vm.toString(amount0), '","expectedAmount1":"');
        obj = string.concat(obj, vm.toString(amount1), '"}');
        return obj;
    }

    function run() public {
        generateMulDivRoundingUpVectors();
        generateTickMathVectors();
        generateGetAmount0DeltaVectors();
        generateGetAmount1DeltaVectors();
        generateGetNextSqrtPriceVectors();
        generateComputeSwapStepVectors();
    }

    function generateMulDivRoundingUpVectors() internal {
        uint256 val96 = 2 ** 96;

        string memory output = "[";
        output = string.concat(output, buildMulDivVector(10, 20, 5));
        output = string.concat(output, ",", buildMulDivVector(10, 3, 4));
        output = string.concat(output, ",", buildMulDivVector(val96, val96, val96));
        output = string.concat(output, ",", buildMulDivVector(1, 1, 1));
        output = string.concat(output, ",", buildMulDivVector(100, 7, 3));
        output = string.concat(output, ",", buildMulDivVector(3, 3, 10));
        output = string.concat(output, ",", buildMulDivVector(1000000, 999999, 1000001));
        output = string.concat(output, ",", buildMulDivVector(100, 50, 10));
        output = string.concat(output, "]");

        vm.writeFile("../../src/__tests__/fixtures/swap-math-vectors.json", output);
    }

    function generateTickMathVectors() internal {
        string memory output = "[";
        output = string.concat(output, buildTickMathVector(0));
        output = string.concat(output, ",", buildTickMathVector(1));
        output = string.concat(output, ",", buildTickMathVector(-1));
        output = string.concat(output, ",", buildTickMathVector(UNI_MIN_TICK));
        output = string.concat(output, ",", buildTickMathVector(UNI_MAX_TICK));
        output = string.concat(output, ",", buildTickMathVector(PERP_MIN_TICK));
        output = string.concat(output, ",", buildTickMathVector(PERP_MAX_TICK));
        output = string.concat(output, ",", buildTickMathVector(1000));
        output = string.concat(output, ",", buildTickMathVector(-1000));
        output = string.concat(output, "]");

        vm.writeFile("../../src/__tests__/fixtures/tick-math-vectors.json", output);
    }

    function generateGetAmount0DeltaVectors() internal {
        uint160 sqrtPriceA = TickMath.getSqrtPriceAtTick(0);
        uint160 sqrtPriceB = TickMath.getSqrtPriceAtTick(100);
        uint128 liquidity = 1000000000000000000;

        string memory output = "[";
        output = string.concat(output, buildAmount0DeltaVector(sqrtPriceA, sqrtPriceB, liquidity, true));
        output = string.concat(output, ",", buildAmount0DeltaVector(sqrtPriceA, sqrtPriceB, liquidity, false));
        output = string.concat(output, ",", buildAmount0DeltaVector(sqrtPriceA, sqrtPriceA, liquidity, true));
        output = string.concat(output, ",", buildAmount0DeltaVector(sqrtPriceA, sqrtPriceB, 0, true));
        output = string.concat(output, ",", buildAmount0DeltaVector(sqrtPriceB, sqrtPriceA, liquidity, true));

        uint160 minSqrt = 4295128739;
        output = string.concat(output, ",", buildAmount0DeltaVector(minSqrt, sqrtPriceA, liquidity, false));

        uint128 largeLiq = type(uint128).max / 2;
        output = string.concat(output, ",", buildAmount0DeltaVector(sqrtPriceA, sqrtPriceB, largeLiq, true));

        uint160 sqrtPriceClose = sqrtPriceA + 1000;
        output = string.concat(output, ",", buildAmount0DeltaVector(sqrtPriceA, sqrtPriceClose, liquidity, true));
        output = string.concat(output, "]");

        vm.writeFile("../../src/__tests__/fixtures/get-amount0-delta-vectors.json", output);
    }

    function generateGetAmount1DeltaVectors() internal {
        uint160 sqrtPriceA = TickMath.getSqrtPriceAtTick(0);
        uint160 sqrtPriceB = TickMath.getSqrtPriceAtTick(100);
        uint128 liquidity = 1000000000000000000;

        string memory output = "[";
        output = string.concat(output, buildAmount1DeltaVector(sqrtPriceA, sqrtPriceB, liquidity, true));
        output = string.concat(output, ",", buildAmount1DeltaVector(sqrtPriceA, sqrtPriceB, liquidity, false));
        output = string.concat(output, ",", buildAmount1DeltaVector(sqrtPriceA, sqrtPriceA, liquidity, true));
        output = string.concat(output, ",", buildAmount1DeltaVector(sqrtPriceA, sqrtPriceB, 0, true));
        output = string.concat(output, ",", buildAmount1DeltaVector(sqrtPriceB, sqrtPriceA, liquidity, true));

        uint160 maxSqrt = 1461446703485210103287273052203988822378723970342;
        output = string.concat(output, ",", buildAmount1DeltaVector(sqrtPriceA, maxSqrt, liquidity, false));

        uint128 largeLiq = type(uint128).max / 2;
        output = string.concat(output, ",", buildAmount1DeltaVector(sqrtPriceA, sqrtPriceB, largeLiq, true));

        uint160 sqrtPriceClose = sqrtPriceA + 1000;
        output = string.concat(output, ",", buildAmount1DeltaVector(sqrtPriceA, sqrtPriceClose, liquidity, true));
        output = string.concat(output, "]");

        vm.writeFile("../../src/__tests__/fixtures/get-amount1-delta-vectors.json", output);
    }

    function generateGetNextSqrtPriceVectors() internal {
        uint160 sqrtPrice = TickMath.getSqrtPriceAtTick(0);
        uint128 liquidity = 1000000000000000000;
        uint256 amount0 = 100000000000000000;

        string memory output = "[";
        output = string.concat(output, buildNextSqrtPriceVector(sqrtPrice, liquidity, 0, true));
        output = string.concat(output, ",", buildNextSqrtPriceVector(sqrtPrice, liquidity, amount0, true));
        output = string.concat(output, ",", buildNextSqrtPriceVector(sqrtPrice, liquidity, amount0, false));
        output = string.concat(output, ",", buildNextSqrtPriceVector(sqrtPrice, 0, amount0, true));

        uint256 largeAmount = 10000000000000000000;
        output = string.concat(output, ",", buildNextSqrtPriceVector(sqrtPrice, liquidity, largeAmount, true));

        uint256 smallAmount = 1000;
        output = string.concat(output, ",", buildNextSqrtPriceVector(sqrtPrice, liquidity, smallAmount, false));

        uint160 highSqrtPrice = 1000000000000000000000000000000;
        output = string.concat(output, ",", buildNextSqrtPriceVector(highSqrtPrice, liquidity, amount0, true));

        uint160 lowSqrtPrice = 10000000000000000000;
        output = string.concat(output, ",", buildNextSqrtPriceVector(lowSqrtPrice, liquidity, amount0, false));
        output = string.concat(output, "]");

        vm.writeFile("../../src/__tests__/fixtures/get-next-sqrt-price-vectors.json", output);
    }

    function generateComputeSwapStepVectors() internal {
        uint160 sqrtPriceCurrent = TickMath.getSqrtPriceAtTick(0);
        uint160 sqrtPriceTargetHigh = TickMath.getSqrtPriceAtTick(100);
        uint160 sqrtPriceTargetLow = TickMath.getSqrtPriceAtTick(-100);
        uint128 liquidity = 1000000000000000000;
        uint256 remainingToken0 = 100000000000000000;

        string memory output = "[";
        output = string.concat(
            output, buildComputeSwapStepVector(sqrtPriceCurrent, sqrtPriceTargetLow, liquidity, remainingToken0, false)
        );

        uint256 remainingToken0_v1 = 50000000000000000;
        output = string.concat(
            output,
            ",",
            buildComputeSwapStepVector(sqrtPriceCurrent, sqrtPriceTargetHigh, liquidity, remainingToken0_v1, true)
        );

        output = string.concat(
            output, ",", buildComputeSwapStepVector(sqrtPriceCurrent, sqrtPriceTargetLow, 0, remainingToken0, false)
        );

        uint256 largeAmount = 1000000000000000000000;
        output = string.concat(
            output, ",", buildComputeSwapStepVector(sqrtPriceCurrent, sqrtPriceTargetLow, liquidity, largeAmount, false)
        );

        output = string.concat(
            output,
            ",",
            buildComputeSwapStepVector(sqrtPriceCurrent, sqrtPriceTargetHigh, liquidity, remainingToken0, true)
        );

        uint256 smallAmount = 1000000;
        output = string.concat(
            output, ",", buildComputeSwapStepVector(sqrtPriceCurrent, sqrtPriceTargetLow, liquidity, smallAmount, false)
        );

        uint128 largeLiq = 10000000000000000000000;
        output = string.concat(
            output,
            ",",
            buildComputeSwapStepVector(sqrtPriceCurrent, sqrtPriceTargetHigh, largeLiq, remainingToken0_v1, true)
        );

        output = string.concat(
            output,
            ",",
            buildComputeSwapStepVector(sqrtPriceCurrent, sqrtPriceCurrent, liquidity, remainingToken0, false)
        );
        output = string.concat(output, "]");

        vm.writeFile("../../src/__tests__/fixtures/compute-swap-step-vectors.json", output);
    }
}
