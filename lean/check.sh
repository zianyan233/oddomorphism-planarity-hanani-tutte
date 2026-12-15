#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
if [[ ${1-} != --locked ]]; then
  exec python3 ./with-lock.py bash ./check.sh --locked
fi
if [[ -n ${MATHLIB_CHECKOUT:-} ]]; then
  test "$(git -C "$MATHLIB_CHECKOUT" rev-parse HEAD)" = 1bbe1d46266bdb340f31dad798f2c8b0dcefcaae
  export LEAN_PATH="$(cd "$MATHLIB_CHECKOUT" && lake env printenv LEAN_PATH)"
else
  if [[ ! -f lake-manifest.json ]]; then lake update; fi
  export LEAN_PATH="$(lake env printenv LEAN_PATH)"
fi
lean --version
echo '$ lean -j1 -DwarningAsError=true ParityPlanarity.lean'
lean -j1 -DwarningAsError=true ParityPlanarity.lean
