#!/bin/bash

echo "======================================================"
echo "svelte-check-rs \$-prefix bug reproduction"
echo "======================================================"
echo ""

echo "--- Step 1: Show transformed TypeScript output ---"
echo "Look for spurious 'let \$from!: __StoreValue<typeof from>' lines"
echo ""
echo "=== Pattern A: \$-prefixed property access ==="
npx svelte-check-rs --workspace . --emit-ts --single-file src/lib/DollarPropAccess.svelte 2>&1
echo ""
echo "=== Pattern B: \$-prefixed callback parameters ==="
npx svelte-check-rs --workspace . --emit-ts --single-file src/lib/DollarParamName.svelte 2>&1
echo ""

echo "--- Step 2: Run svelte-check-rs (populates cache + uses tsgo) ---"
echo ""
npx svelte-check-rs --workspace . 2>&1 || true
echo ""

echo "--- Step 3: Run legacy svelte-check ---"
echo ""
npx svelte-check --tsconfig ./tsconfig.json 2>&1 || true
echo ""

echo "--- Step 4: Run tsc directly on generated cache files ---"
echo "(tsc catches the errors that tsgo misses)"
echo ""

CACHE_DIR=$(find node_modules/.cache/svelte-check-rs -maxdepth 1 -mindepth 1 -type d -not -name compiler-diagnostics | head -1)

if [ -z "$CACHE_DIR" ]; then
  echo "ERROR: cache directory not found."
  exit 1
fi

echo "Pattern A (DollarPropAccess.svelte) - \$from/\$to property access:"
npx tsc --noEmit --ignoreConfig --strict "$CACHE_DIR/src/lib/DollarPropAccess.svelte.ts" 2>&1 | grep -E 'TS2552|TS2304' || echo "(no TS2552/TS2304 errors from tsc --strict alone)"
echo ""

echo "Pattern B (DollarParamName.svelte) - \$item/\$val callback params:"
npx tsc --noEmit --ignoreConfig --strict "$CACHE_DIR/src/lib/DollarParamName.svelte.ts" 2>&1 | grep -E 'TS2552|TS2304' || echo "(no TS2552/TS2304 errors from tsc --strict alone)"
echo ""

echo "======================================================"
echo "Summary"
echo "======================================================"
echo ""
echo "The transformed TypeScript output contains spurious store alias"
echo "declarations for \$-prefixed identifiers that are NOT store references."
echo ""
echo "In scan_store_subscriptions (crates/svelte-transformer/src/runes.rs),"
echo "any \$identifier pattern is treated as a Svelte store subscription."
echo "The scanner does not check whether the \$ is preceded by a dot"
echo "(property access like obj.\$from) or appears as a callback parameter"
echo "name ((\$item) => ...). This causes the transformer to emit spurious"
echo "store aliases like:"
echo ""
echo "  let \$from!: __StoreValue<typeof from>;  // 'from' does not exist"
echo "  let \$item!: __StoreValue<typeof item>;  // 'item' does not exist"
echo ""
echo "These reference bare names (from, item, val) that have no declaration"
echo "in scope, producing TS2552/TS2304 errors under tsc."
echo ""
echo "Note: tsgo (v7.0.0-dev) does not currently report these errors, so"
echo "svelte-check-rs's CLI output may appear clean despite the incorrect"
echo "transform. The bug is visible via --emit-ts and confirmed by running"
echo "tsc on the generated files."
