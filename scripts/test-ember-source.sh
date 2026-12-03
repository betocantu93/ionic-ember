#!/usr/bin/env bash
# Runs the ionic-ember and ionic-ember-router suites against another ember-source, the way the CI matrix entry
# does (.github/workflows/ci.yml), then puts the manifests and lockfile back and reinstalls the default Ember.
#
#   scripts/test-ember-source.sh 7.5.0-beta.4            # both suites
#   scripts/test-ember-source.sh 7.5.0-beta.4 router     # router suite only
#
# On ember-source >= 7.5 it sets VITE_EXPECT_ROUTE_MANAGER=true, so the strategy A tests
# (packages/ionic-ember-router/tests/acceptance/route-manager-test.gts) fail instead of skipping if the Route
# Manager API is not found. Needs chromium on PATH (see docs/DESIGN.md section 10) and CI=true for headless runs.
set -euo pipefail

version="${1:?usage: scripts/test-ember-source.sh <ember-source version> [all|router]}"
which="${2:-all}"
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

backup="$(mktemp -d)"
cp pnpm-lock.yaml "$backup/pnpm-lock.yaml"
cp packages/ionic-ember/package.json "$backup/ionic-ember.json"
cp packages/ionic-ember-router/package.json "$backup/ionic-ember-router.json"
restore() {
  cp "$backup/pnpm-lock.yaml" pnpm-lock.yaml
  cp "$backup/ionic-ember.json" packages/ionic-ember/package.json
  cp "$backup/ionic-ember-router.json" packages/ionic-ember-router/package.json
  rm -rf "$backup"
  pnpm install --frozen-lockfile >/dev/null
}
trap restore EXIT

pnpm --filter ionic-ember add -D "ember-source@$version"
pnpm --filter ionic-ember-router add -D "ember-source@$version"

case "$version" in
  7.[0-4].* | 6.* | 5.*) ;;
  *) export VITE_EXPECT_ROUTE_MANAGER=true ;;
esac

if [ "$which" = all ]; then pnpm --filter ionic-ember test; fi
pnpm --filter ionic-ember build
pnpm --filter ionic-ember-router test
