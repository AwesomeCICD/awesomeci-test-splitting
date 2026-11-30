"use strict";

function sessionClock(issuedAtMs, ttlMs, nowMs) {
  const remaining = issuedAtMs + ttlMs - nowMs;
  return { expired: remaining <= 0, remainingMs: Math.max(0, remaining) };
}

module.exports = { sessionClock };
