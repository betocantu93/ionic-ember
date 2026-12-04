# Benchmarks

`demo/bench/run.mjs` measures the docs demo (`demo/`), built for production, in headless Chromium:

- **Navigation:** the time from a click (dispatched inside the page, no Playwright round trip) to the frame where the
  target page is the only visible page of its outlet and Ionic shows it. Ionic animations off
  (`?ionic:animated=false`), so this is the router's and Ember's own cost, not the 500 ms of a slide.
  `--animated` measures with animations.
- **Boot:** a cold load of a deep link (`#/navigation/item/1`) until its page settles.
- **Bundle:** gzip size of the demo's JS.
- Phone-sized viewport (390×844), iOS mode, CPU throttled 4× (`--cpu=`), 40 iterations per scenario (`--runs=`).

```bash
pnpm --filter demo build
```

```bash
cd demo && node bench/run.mjs <label> --runs=40
```

```bash
cd demo && node bench/compare.mjs <label-a> <label-b>
```

`--dist=<path>` benchmarks another build (for example a worktree of `main`).

## Noise

Two runs of the same build differ by up to 16% in a scenario's median (2026-12-04, cloud container). Comparisons
below interleave the builds (A, B, A, B, A, B) and pool the three runs of each: 120 samples per scenario, 45 for
boot. Differences under ~15% are noise.

## Results

### Ember's built-in resolver instead of ember-strict-application-resolver (2026-12-04)

Medians, ms, main (`0dbb420`) vs. the resolver change. Both on ember-source 7.4.2.

| Scenario | main | built-in resolver | |
| --- | --- | --- | --- |
| boot (deep link) | 390 | 380 | -3% |
| push | 46.7 | 53.0 | +13% |
| push (other param) | 52.8 | 52.3 | -1% |
| back | 41.8 | 40.3 | -4% |
| back to root | 44.7 | 44.1 | -1% |
| tab switch | 30.5 | 32.7 | +7% |
| tab switch back | 29.9 | 30.2 | +1% |
| JS gzip | 380.5 KB | 380.0 KB | |

No difference beyond noise. What the change did bring is coverage: with Ember's substates on, 5 loading tests
failed, which found a bug (an `isIntermediate` `routeWillChange` was taken for a new navigation), now fixed.
