"use strict";

function cdnWarmup(paths, edgeCount) {
  return paths.flatMap((p) => Array.from({ length: edgeCount }, (_, i) => `edge-${i + 1}:${p}`));
}

module.exports = { cdnWarmup };
