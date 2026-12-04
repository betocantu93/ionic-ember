import { module, test } from 'qunit';
// From the package entry: `generateId` is public API, as in @ionic/react.
import { generateId } from '#src/index.ts';

module('generate-id', function () {
  test('counts up per type, as strings', function (assert) {
    const a = Number(generateId('generate-id-test-a'));
    assert.strictEqual(generateId('generate-id-test-a'), String(a + 1));
    assert.strictEqual(generateId('generate-id-test-b'), '1');
    assert.strictEqual(generateId('generate-id-test-a'), String(a + 2));
  });

  test('defaults to the main counter', function (assert) {
    const first = Number(generateId());
    assert.strictEqual(generateId('main'), String(first + 1));
  });
});
