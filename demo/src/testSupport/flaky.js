"use strict";

// Demo-only flakiness for the Test Analysis dashboard (issue #10).
// Off unless DEMO_FLAKY=1 (set by CI on the develop branch only).
// When on, the flaky tests fail only during one UTC hour, which lines up
// with one of the three daily scheduled develop runs (01/13/19 UTC).
// Same commit passing in two runs and failing in one = flaky in Insights.
// DEMO_FLAKY_FORCE=1 makes them fail regardless (for verification).
function shouldFlake() {
  if (process.env.DEMO_FLAKY_FORCE === "1") return true;
  if (process.env.DEMO_FLAKY !== "1") return false;
  const failHour = Number(process.env.DEMO_FLAKY_FAIL_HOUR_UTC || 13);
  return new Date().getUTCHours() === failHour;
}

module.exports = { shouldFlake };
