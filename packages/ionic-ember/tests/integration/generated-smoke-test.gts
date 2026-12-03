import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import * as Generated from '#src/components/generated/index.ts';
import { GENERATED_TAGS } from '#src/components/generated/tags.ts';

const pascal = (tag: string) =>
  tag
    .split('-')
    .map((s) => s[0]!.toUpperCase() + s.slice(1))
    .join('');

module('Integration | generated components', function (hooks) {
  setupRenderingTest(hooks);

  test('71 components are generated, the same set as @ionic/react minus IonNav', function (assert) {
    assert.strictEqual(GENERATED_TAGS.length, 71);
    assert.false((GENERATED_TAGS as readonly string[]).includes('ion-nav'));
  });

  for (const tag of GENERATED_TAGS) {
    test(`<${pascal(tag)}> renders <${tag}> and defines the element`, async function (this: RenderingTestContext, assert) {
      const C = (Generated as Record<string, unknown>)[pascal(tag)] as typeof Generated.IonBadge;
      assert.ok(C, `${pascal(tag)} is exported`);
      await render(<template><C data-test-el /></template>);
      const el = this.element.querySelector('[data-test-el]')!;
      assert.strictEqual(el.tagName.toLowerCase(), tag);
      assert.ok(customElements.get(tag), 'custom element is defined');
    });
  }
});
