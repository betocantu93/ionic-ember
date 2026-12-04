import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render, rerender, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import {
  IonInput,
  IonToggle,
  IonBadge,
  IonSearchbar,
} from '#src/components/generated/index.ts';
import IonBackButton from '#src/components/ion-back-button.gts';
import type { TOC } from '@ember/component/template-only';
import { hydrated, ionReady } from '../helpers/wait-for-ion.ts';

class State {
  @tracked label = 'Name';
  @tracked value = 'a';
  @tracked disabled = false;
  @tracked id: string | undefined = 'first';
  @tracked handler: (e: Event) => void = () => {};
  @tracked checked = false;
}

module('Integration | ionBind | props', function (hooks) {
  setupRenderingTest(hooks);

  test('args are assigned as element properties, not attributes', async function (this: RenderingTestContext, assert) {
    const s = new State();
    await render(
      <template>
        <IonInput
          @label={{s.label}}
          @value={{s.value}}
          @labelPlacement="floating"
        />
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-input'));
    assert.strictEqual(el.label, 'Name');
    assert.strictEqual(el.value, 'a');
    assert.strictEqual(el.labelPlacement, 'floating');
    s.value = 'b';
    await rerender();
    assert.strictEqual(el.value, 'b', 'updates flow down');
  });

  test('an arg that is not passed does not erase the component default', async function (this: RenderingTestContext, assert) {
    await render(<template><IonSearchbar /></template>);
    const el = await hydrated(this.element.querySelector('ion-searchbar'));
    assert.strictEqual(
      el.debounce,
      undefined,
      'debounce keeps its (undefined) default',
    );
    assert.true(
      el.animated === false || el.animated === true,
      'animated keeps a boolean default',
    );
    assert.strictEqual(
      el.searchIcon,
      undefined,
      'searchIcon keeps its default',
    );
  });

  test('a boolean false arg is a false property and never a "false" attribute', async function (this: RenderingTestContext, assert) {
    const s = new State();
    await render(
      <template>
        <IonToggle @disabled={{s.disabled}}>T</IonToggle>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-toggle'));
    assert.false(el.disabled);
    assert.notOk(el.getAttribute('disabled'), 'no disabled="false" attribute');
    s.disabled = true;
    await rerender();
    assert.true(el.disabled);
  });

  test('...attributes disabled={{false}} removes the attribute', async function (this: RenderingTestContext, assert) {
    const s = new State();
    await render(
      <template>
        <IonToggle disabled={{s.disabled}}>T</IonToggle>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-toggle'));
    assert.false(el.hasAttribute('disabled'));
    assert.false(el.disabled);
  });

  test('a nullish native property removes the attribute (no id="undefined")', async function (this: RenderingTestContext, assert) {
    const s = new State();
    await render(
      <template>
        <IonBadge @id={{s.id}}>1</IonBadge>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-badge'));
    assert.strictEqual(el.id, 'first');
    s.id = undefined;
    await rerender();
    assert.false(el.hasAttribute('id'), 'attribute removed');
    assert.notStrictEqual(el.getAttribute('id'), 'undefined');
  });

  test('@onIonX listens for ionX, and swapping the handler keeps one listener', async function (this: RenderingTestContext, assert) {
    const s = new State();
    const calls: string[] = [];
    s.handler = () => calls.push('first');
    await render(
      <template>
        <IonToggle @onIonChange={{s.handler}}>T</IonToggle>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-toggle'));
    el.dispatchEvent(
      new CustomEvent('ionChange', { detail: { checked: true } }),
    );
    s.handler = () => calls.push('second');
    await rerender();
    el.dispatchEvent(
      new CustomEvent('ionChange', { detail: { checked: false } }),
    );
    assert.deepEqual(
      calls,
      ['first', 'second'],
      'each event calls the current handler once',
    );
  });

  test('a real user toggle fires @onIonChange with the detail', async function (this: RenderingTestContext, assert) {
    let detail: unknown;
    const onChange = (e: CustomEvent<unknown>) => (detail = e.detail);
    await render(
      <template>
        <IonToggle @onIonChange={{onChange}}>T</IonToggle>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-toggle'));
    await ionReady(el);
    el.click();
    await settled();
    assert.deepEqual(detail, { checked: true, value: 'on' });
  });

  test('@onUpdate is a two-way binding that ignores events bubbling from children', async function (this: RenderingTestContext, assert) {
    const s = new State();
    const setChecked = (v: boolean) => (s.checked = v);
    await render(
      <template>
        <IonToggle @checked={{s.checked}} @onUpdate={{setChecked}}>
          <span class="child">T</span>
        </IonToggle>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-toggle'));
    el.querySelector('.child')!.dispatchEvent(
      new CustomEvent('ionChange', {
        bubbles: true,
        detail: { checked: true },
      }),
    );
    assert.false(s.checked, 'event from a child is ignored');
    el.dispatchEvent(
      new CustomEvent('ionChange', { detail: { checked: true } }),
    );
    await settled();
    assert.true(s.checked, 'own event updates');
    assert.true(el.checked, 'and the new value flows back down');
  });
});

/**
 * @ionic/react's `createReactComponent` builds the hand-rolled wrappers (`IonBackButton`, `IonTabButton`, ... in
 * `inner-proxies.ts`); here those are templates with `{{ionBind}}` and `...attributes`, like `IonBackButton`. The
 * generated wrappers (`IonInput`) are built the same way. Both run each case: a prop is an `@arg` (a property; core
 * reflects `disabled`), and the attribute form goes through `...attributes`.
 */
class BoolState {
  @tracked disabled: boolean | undefined = false;
  @tracked id: string | undefined;
}

module(
  'bind-props | createReactComponent boolean attributes',
  function (hooks) {
    setupRenderingTest(hooks);

    async function renderBoth(this: RenderingTestContext, s: BoolState) {
      await render(
        <template>
          <IonBackButton id="arg" @disabled={{s.disabled}} />
          <IonBackButton id="attr" disabled={{s.disabled}} />
          <IonInput id="input-arg" @disabled={{s.disabled}} />
          <IonInput id="input-attr" disabled={{s.disabled}} />
        </template>,
      );
      const els = Array.from(
        this.element.querySelectorAll<HTMLElement>(
          'ion-back-button, ion-input',
        ),
      );
      for (const el of els) {
        await hydrated(el);
        await ionReady(el);
      }
      return els;
    }

    test('should not leave a disabled="false" attribute when disabled={false}', async function (this: RenderingTestContext, assert) {
      const s = new BoolState();
      const els = await renderBoth.call(this, s);

      for (const el of els) assert.false(el.hasAttribute('disabled'), el.id);
    });

    test('should preserve aria-* attributes set to false', async function (this: RenderingTestContext, assert) {
      // Glimmer drops an attribute bound to `{{false}}` on any element, so the false value is the string "false".
      // `ion-input` moves aria-* from its host to the native input; the value must arrive there unchanged.
      await render(<template><IonInput aria-expanded="false" /></template>);
      const el = await hydrated(this.element.querySelector('ion-input'));
      const native = el.querySelector('input')!;

      assert.strictEqual(native.getAttribute('aria-expanded'), 'false');
    });

    test('should keep the disabled attribute when disabled={true}', async function (this: RenderingTestContext, assert) {
      const s = new BoolState();
      s.disabled = true;
      const els = await renderBoth.call(this, s);

      for (const el of els) assert.true(el.hasAttribute('disabled'), el.id);
    });

    test('should drop the attribute when toggling disabled true -> false', async function (this: RenderingTestContext, assert) {
      const s = new BoolState();
      s.disabled = true;
      const els = await renderBoth.call(this, s);

      s.disabled = false;
      await rerender();
      for (const el of els) await ionReady(el); // Stencil reflects on its next render

      for (const el of els) assert.false(el.hasAttribute('disabled'), el.id);
    });
  },
);

/** `Wrapper` of the upstream spec, once per spelling: `@id` (property) and `id` (attribute), on both wrappers. */
interface IdSignature {
  Args: { id?: string };
}
const idWrappers = [
  <template><IonBackButton @id={{@id}} /></template>,
  <template><IonBackButton id={{@id}} /></template>,
  <template><IonInput @id={{@id}} /></template>,
  <template><IonInput id={{@id}} /></template>,
] as TOC<IdSignature>[];

// Fixes https://github.com/ionic-team/ionic-framework/issues/31344
module(
  'bind-props | createReactComponent nullish reflected props',
  function (hooks) {
    setupRenderingTest(hooks);

    test('should not render an attribute for an unset optional prop', async function (this: RenderingTestContext, assert) {
      for (const [i, Wrapper] of idWrappers.entries()) {
        await render(<template><Wrapper /></template>);
        const el = await hydrated(
          this.element.querySelector('ion-back-button, ion-input'),
        );

        assert.false(el.hasAttribute('id'), `variant ${i}`);
        assert.false(el.outerHTML.includes('undefined'), el.outerHTML);
      }
    });

    test('should remove the attribute when the prop goes back to undefined', async function (this: RenderingTestContext, assert) {
      for (const [i, Wrapper] of idWrappers.entries()) {
        const s = new BoolState();
        s.id = 'real-id';
        await render(<template><Wrapper @id={{s.id}} /></template>);
        const el = await hydrated(
          this.element.querySelector('ion-back-button, ion-input'),
        );
        assert.strictEqual(el.getAttribute('id'), 'real-id', `variant ${i}`);

        s.id = undefined;
        await rerender();

        assert.false(el.hasAttribute('id'), `variant ${i}`);
      }
    });
  },
);
