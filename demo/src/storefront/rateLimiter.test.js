// Storefront edge tests. One test here is deliberately flaky (see testSupport/flaky.js).
"use strict";

const { rateLimiter } = require("./rateLimiter");
const { delay } = require("../testSupport/delay");
const { shouldFlake } = require("../testSupport/flaky");

describe("storefront/rateLimiter", () => {
  test("rateLimiter case 1", async () => {
    await delay();
    expect(rateLimiter(10, 137).allowed).toBe(10);
  });
  test("rateLimiter case 2", async () => {
    await delay();
    expect(rateLimiter(10, 274).allowed).toBe(10);
  });
  test("rateLimiter case 3", async () => {
    await delay();
    expect(rateLimiter(10, 411).allowed).toBe(10);
  });
  test("rateLimiter case 4", async () => {
    await delay();
    expect(rateLimiter(10, 548).allowed).toBe(10);
  });
  test("rateLimiter case 5", async () => {
    await delay();
    expect(rateLimiter(10, 685).allowed).toBe(10);
  });
  test("rateLimiter case 6", async () => {
    await delay();
    expect(rateLimiter(10, 822).allowed).toBe(10);
  });
  test("rateLimiter case 7", async () => {
    await delay();
    expect(rateLimiter(10, 959).allowed).toBe(10);
  });
  test("rateLimiter case 8", async () => {
    await delay();
    expect(rateLimiter(10, 1096).allowed).toBe(10);
  });
  test("rateLimiter case 9", async () => {
    await delay();
    expect(rateLimiter(10, 1233).allowed).toBe(10);
  });
  test("rateLimiter case 10", async () => {
    await delay();
    expect(rateLimiter(10, 1370).allowed).toBe(10);
  });
  test("rateLimiter case 11", async () => {
    await delay();
    expect(rateLimiter(10, 1507).allowed).toBe(10);
  });
  test("rateLimiter case 12", async () => {
    await delay();
    expect(rateLimiter(10, 1644).allowed).toBe(10);
  });
  test("admits a burst of checkout calls without tripping the shared limiter", async () => {
    await delay();
    if (shouldFlake()) {
      throw new Error("429 from shared limiter: bucket was drained by a parallel worker");
    }
    expect(true).toBe(true);
  });
});
