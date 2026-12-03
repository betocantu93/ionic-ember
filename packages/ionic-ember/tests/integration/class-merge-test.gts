import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render, rerender } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { IonChip, IonLabel } from '#src/components/generated/index.ts';
import { hydrated } from '../helpers/wait-for-ion.ts';

class State {
  @tracked cls = 'one two';
  @tracked color = 'primary';
}

module('Integration | ionBind | classes', function (hooks) {
  setupRenderingTest(hooks);

  test('a dynamic class= keeps Stencil host classes', async function (this: RenderingTestContext, assert) {
    const s = new State();
    await render(<template><IonChip class={{s.cls}} @color={{s.color}}>C</IonChip></template>);
    const el = await hydrated(this.element.querySelector('ion-chip'));
    assert.dom(el).hasClass('one').hasClass('two').hasClass('hydrated').hasClass('md').hasClass('ion-color-primary');

    s.cls = 'two three';
    await rerender();
    assert.dom(el).doesNotHaveClass('one', 'dropped user class removed');
    assert.dom(el).hasClass('two').hasClass('three');
    assert.dom(el).hasClass('hydrated', 'Stencil class kept').hasClass('md');
    assert.dom(el).hasClass('ion-color-primary', 'color class kept');
  });

  test('@class merges the same way', async function (this: RenderingTestContext, assert) {
    const s = new State();
    await render(<template><IonLabel @class={{s.cls}}>L</IonLabel></template>);
    const el = await hydrated(this.element.querySelector('ion-label'));
    assert.dom(el).hasClass('one').hasClass('two').hasClass('hydrated');
    s.cls = 'three';
    await rerender();
    assert.dom(el).doesNotHaveClass('one').doesNotHaveClass('two').hasClass('three').hasClass('hydrated');
  });

  test('static class= is kept with Stencil classes', async function (this: RenderingTestContext, assert) {
    await render(<template><IonChip class="static">C</IonChip></template>);
    const el = await hydrated(this.element.querySelector('ion-chip'));
    assert.dom(el).hasClass('static').hasClass('hydrated');
  });
});
