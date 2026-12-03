/**
 * src/core and src/history stay framework-free (DESIGN 9.2): the same rule eslint enforces
 * (`@typescript-eslint/no-restricted-imports` in eslint.config.mjs), checked on the sources that are built.
 */
import { module, test } from 'qunit';

const sources = import.meta.glob<string>(
  ['../../src/core/**/*.ts', '../../src/history/**/*.ts'],
  {
    query: '?raw',
    import: 'default',
    eager: true,
  },
);

const IMPORT =
  /^\s*(import|export)\s+(type\s+)?[^'"]*?from\s+['"]([^'"]+)['"]|^\s*import\s+['"]([^'"]+)['"]/gm;

module('core imports', function () {
  test('core and history modules were found', function (assert) {
    const names = Object.keys(sources).map((p) => p.replace(/^.*\/src\//, ''));
    for (const expected of [
      'core/location-history.ts',
      'core/view-stacks.ts',
      'core/view-item.ts',
      'core/route-info.ts',
      'core/history-change.ts',
      'core/transition.ts',
      'history/adapter.ts',
      'history/browser.ts',
      'history/memory.ts',
    ]) {
      assert.true(names.includes(expected), expected);
    }
  });

  test('no Ember import; only @glimmer/tracking; ionic-ember for types only', function (assert) {
    const offenders: string[] = [];
    for (const [path, source] of Object.entries(sources)) {
      for (const match of source.matchAll(IMPORT)) {
        const isType = Boolean(match[2]);
        const specifier = match[3] ?? match[4] ?? '';
        const bad =
          /^(@ember\/|ember-source|@embroider\/)/.test(specifier) ||
          (specifier.startsWith('@glimmer/') &&
            specifier !== '@glimmer/tracking') ||
          (specifier === 'ionic-ember' && !isType) ||
          !(
            specifier.startsWith('.') ||
            specifier.startsWith('@glimmer/') ||
            specifier === 'ionic-ember'
          );
        if (bad) offenders.push(`${path}: ${specifier}`);
      }
    }
    assert.deepEqual(offenders, []);
  });
});
