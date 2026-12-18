import assert from "node:assert/strict";
import { test } from "node:test";
import { bundleQuantity, rentalCoefficient } from "../src/lib/bundle-calculation.ts";

test("charges the established multi-day equipment rates", () => {
  assert.deepEqual([1, 2, 3, 4, 5].map(rentalCoefficient), [1, 1.6, 2.1, 2.5, 2.9]);
});

const position = {
  baseQuantity: 2,
  quantityMode: "per_guests",
  stepSize: 50,
  quantityPerStep: 1,
  minQuantity: null,
  maxQuantity: 5,
};

test("uses the published quantity rule and cap", () => {
  assert.deepEqual(bundleQuantity(position, 51), { quantity: 4, needsReview: false });
  assert.deepEqual(bundleQuantity(position, 201), { quantity: 5, needsReview: false });
});

test("keeps the base quantity when the event requires manual sizing", () => {
  assert.deepEqual(bundleQuantity(position), { quantity: 2, needsReview: true });
  assert.deepEqual(bundleQuantity({ ...position, quantityMode: "per_area" }, 80), {
    quantity: 2,
    needsReview: true,
  });
});
