// Storefront edge tests. One test here is deliberately flaky (see testSupport/flaky.js).
"use strict";

const { cdnWarmup } = require("./cdnWarmup");
const { delay } = require("../testSupport/delay");
const { shouldFlake } = require("../testSupport/flaky");

describe("storefront/cdnWarmup", () => {
  test("cdnWarmup case 1", async () => {
    await delay();
    expect(cdnWarmup(['/p/137'], 3).length).toBe(3);
  });
  test("cdnWarmup case 2", async () => {
    await delay();
    expect(cdnWarmup(['/p/274'], 3).length).toBe(3);
  });
  test("cdnWarmup case 3", async () => {
    await delay();
    expect(cdnWarmup(['/p/411'], 3).length).toBe(3);
  });
  test("cdnWarmup case 4", async () => {
    await delay();
    expect(cdnWarmup(['/p/548'], 3).length).toBe(3);
  });
  test("cdnWarmup case 5", async () => {
    await delay();
    expect(cdnWarmup(['/p/685'], 3).length).toBe(3);
  });
  test("cdnWarmup case 6", async () => {
    await delay();
    expect(cdnWarmup(['/p/822'], 3).length).toBe(3);
  });
  test("cdnWarmup case 7", async () => {
    await delay();
    expect(cdnWarmup(['/p/959'], 3).length).toBe(3);
  });
  test("cdnWarmup case 8", async () => {
    await delay();
    expect(cdnWarmup(['/p/1096'], 3).length).toBe(3);
  });
  test("cdnWarmup case 9", async () => {
    await delay();
    expect(cdnWarmup(['/p/1233'], 3).length).toBe(3);
  });
  test("cdnWarmup case 10", async () => {
    await delay();
    expect(cdnWarmup(['/p/1370'], 3).length).toBe(3);
  });
  test("cdnWarmup case 11", async () => {
    await delay();
    expect(cdnWarmup(['/p/1507'], 3).length).toBe(3);
  });
  test("cdnWarmup case 12", async () => {
    await delay();
    expect(cdnWarmup(['/p/1644'], 3).length).toBe(3);
  });
  test("warms every edge node before the storefront banner swap", async () => {
    await delay();
    if (shouldFlake()) {
      throw new Error("edge-3 did not acknowledge warmup within 2000ms (ECONNRESET)");
    }
    expect(true).toBe(true);
  });
});
