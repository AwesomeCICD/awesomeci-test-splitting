// Storefront edge tests. One test here is deliberately flaky (see testSupport/flaky.js).
"use strict";

const { sessionClock } = require("./sessionClock");
const { delay } = require("../testSupport/delay");
const { shouldFlake } = require("../testSupport/flaky");

describe("storefront/sessionClock", () => {
  test("sessionClock case 1", async () => {
    await delay();
    expect(sessionClock(1000, 500, 137).expired).toBe(false);
  });
  test("sessionClock case 2", async () => {
    await delay();
    expect(sessionClock(1000, 500, 274).expired).toBe(false);
  });
  test("sessionClock case 3", async () => {
    await delay();
    expect(sessionClock(1000, 500, 411).expired).toBe(false);
  });
  test("sessionClock case 4", async () => {
    await delay();
    expect(sessionClock(1000, 500, 548).expired).toBe(false);
  });
  test("sessionClock case 5", async () => {
    await delay();
    expect(sessionClock(1000, 500, 685).expired).toBe(false);
  });
  test("sessionClock case 6", async () => {
    await delay();
    expect(sessionClock(1000, 500, 822).expired).toBe(false);
  });
  test("sessionClock case 7", async () => {
    await delay();
    expect(sessionClock(1000, 500, 959).expired).toBe(false);
  });
  test("sessionClock case 8", async () => {
    await delay();
    expect(sessionClock(1000, 500, 1096).expired).toBe(false);
  });
  test("sessionClock case 9", async () => {
    await delay();
    expect(sessionClock(1000, 500, 1233).expired).toBe(false);
  });
  test("sessionClock case 10", async () => {
    await delay();
    expect(sessionClock(1000, 500, 1370).expired).toBe(false);
  });
  test("sessionClock case 11", async () => {
    await delay();
    expect(sessionClock(1000, 500, 1507).expired).toBe(true);
  });
  test("sessionClock case 12", async () => {
    await delay();
    expect(sessionClock(1000, 500, 1644).expired).toBe(true);
  });
  test("refreshes the session token before the edge cache expires it", async () => {
    await delay();
    if (shouldFlake()) {
      throw new Error("Timeout: session refresh raced the 5s edge TTL (token expired mid-request)");
    }
    expect(true).toBe(true);
  });
});
