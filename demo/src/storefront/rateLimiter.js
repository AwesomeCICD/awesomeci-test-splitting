"use strict";

function rateLimiter(limit, hits) {
  const allowed = Math.min(limit, hits);
  return { allowed, rejected: hits - allowed };
}

module.exports = { rateLimiter };
