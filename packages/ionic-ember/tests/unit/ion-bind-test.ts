import { module, test } from 'qunit';
import { setupTest } from 'ember-qunit';
import type { TestContext } from '@ember/test-helpers';
import { destroy } from '@ember/destroyable';
import IonBind from '#src/modifiers/ion-bind.ts';

/**
 * `attachProps(node, newProps, oldProps)` from @ionic/react's `react-component-lib/utils` is `ionBind` here. Each
 * `attachProps` call is one `modify` of the same modifier instance, which is what Glimmer does on every tracked
 * change of the args (so `oldProps` is the previous call).
 */
interface Context extends TestContext {
  bind: (el: HTMLElement, props: Record<string, unknown>) => void;
}

function setupIonBind(hooks: NestedHooks): void {
  setupTest(hooks);
  const instances: IonBind[] = [];
  hooks.beforeEach(function (this: Context) {
    const bound = new WeakMap<HTMLElement, IonBind>();
    this.bind = (el, props) => {
      let modifier = bound.get(el);
      if (!modifier) {
        modifier = new IonBind(this.owner, { positional: [props], named: {} });
        bound.set(el, modifier);
        instances.push(modifier);
      }
      modifier.modify(el, [props], {});
    };
  });
  hooks.afterEach(function () {
    for (const modifier of instances.splice(0)) destroy(modifier);
  });
}

/** Records the `addEventListener` / `removeEventListener` calls made on `el`. */
function spyListeners(el: HTMLElement): {
  added: string[];
  removed: string[];
} {
  const added: string[] = [];
  const removed: string[] = [];
  const add = el.addEventListener.bind(el);
  const remove = el.removeEventListener.bind(el);
  el.addEventListener = ((
    name: string,
    listener: EventListenerOrEventListenerObject,
    options?: boolean | AddEventListenerOptions,
  ) => {
    added.push(name);
    add(name, listener, options);
  }) as typeof el.addEventListener;
  el.removeEventListener = ((
    name: string,
    listener: EventListenerOrEventListenerObject,
    options?: boolean | EventListenerOptions,
  ) => {
    removed.push(name);
    remove(name, listener, options);
  }) as typeof el.removeEventListener;
  return { added, removed };
}

module('ion-bind | syncEvent', function (hooks) {
  setupIonBind(hooks);

  test('should add event on sync and readd on additional syncs', function (this: Context, assert) {
    // Adapted: React removes and re-adds its listener on each sync so they don't double up. ionBind keeps one stable
    // listener per event and swaps the handler it calls, so a later sync neither removes nor adds.
    const div = document.createElement('div');
    const { added, removed } = spyListeners(div);
    const calls: Event[] = [];
    const ionClickCallback = (e: Event) => calls.push(e);

    this.bind(div, { onIonClick: ionClickCallback });
    assert.deepEqual(removed, [], 'nothing removed on the first sync');
    assert.deepEqual(added, ['ionClick'], 'listener added for ionClick');

    this.bind(div, { onIonClick: ionClickCallback });
    assert.deepEqual(removed, [], 'no listener removed on the second sync');
    assert.deepEqual(added, ['ionClick'], 'and none added: still one listener');

    const event = new CustomEvent('ionClick', { detail: 'test' });
    div.dispatchEvent(event);
    assert.deepEqual(calls, [event], 'the callback ran, once');

    const swapped: Event[] = [];
    this.bind(div, { onIonClick: (e: Event) => swapped.push(e) });
    div.dispatchEvent(new CustomEvent('ionClick'));
    assert.strictEqual(calls.length, 1, 'the old handler is not called');
    assert.strictEqual(swapped.length, 1, 'the new handler is');
    assert.deepEqual(added, ['ionClick'], 'swapping did not add a listener');
  });
});

module('ion-bind | attachProps', function (hooks) {
  setupIonBind(hooks);

  test('should pass props to a dom node', function (this: Context, assert) {
    // Adapted: `children`, `style` and `ref` are not args in Ember (block, `...attributes`, modifiers). Ember has no
    // synthetic events, so `@onClick` gets its own listener where React leaves `click` to its event system.
    const onIonClickCallback = () => {};
    const testprop = ['red'];
    const div = document.createElement('div');
    document.querySelector('#ember-testing')!.append(div);
    const { added } = spyListeners(div);

    this.bind(div, {
      onClick: () => {},
      onIonClick: onIonClickCallback,
      testprop,
    });

    assert.strictEqual(
      (div as unknown as { testprop: unknown }).testprop,
      testprop,
    );
    assert.deepEqual((div as unknown as { testprop: unknown }).testprop, [
      'red',
    ]);
    assert.strictEqual(getComputedStyle(div).display, 'block');
    assert.deepEqual(added, ['click', 'ionClick'], 'one listener per @on* arg');
    div.remove();
  });
});

module('ion-bind | attachProps nullish reflected props', function (hooks) {
  setupIonBind(hooks);

  test('should not write an attribute for a reflected prop passed as undefined', function (this: Context, assert) {
    const div = document.createElement('div');

    this.bind(div, { id: undefined, title: undefined, slot: undefined });

    assert.false(div.hasAttribute('id'));
    assert.false(div.hasAttribute('title'));
    assert.false(div.hasAttribute('slot'));
  });

  test('should not write an attribute for a reflected prop passed as null', function (this: Context, assert) {
    const div = document.createElement('div');

    this.bind(div, { id: null, title: null });

    assert.false(div.hasAttribute('id'));
    assert.false(div.hasAttribute('title'));
  });

  test('should remove the attribute when a reflected prop becomes undefined', function (this: Context, assert) {
    const div = document.createElement('div');
    this.bind(div, { id: 'real-id' });
    assert.strictEqual(div.getAttribute('id'), 'real-id');

    this.bind(div, { id: undefined });

    assert.false(div.hasAttribute('id'));
  });

  test('should remove both attribute spellings of a camel cased reflected prop', function (this: Context, assert) {
    const div = document.createElement('div');
    this.bind(div, { accessKey: 'k' });
    assert.strictEqual(
      div.getAttribute('accesskey'),
      'k',
      'the property reflects',
    );

    this.bind(div, { accessKey: undefined });

    assert.false(div.hasAttribute('accesskey'));
    assert.false(div.hasAttribute('access-key'));
  });

  test('should not leave a stringified value for a nullish enumerated prop', function (this: Context, assert) {
    const div = document.createElement('div');

    // Assigning `undefined` gives `draggable="false"` and `translate="no"`, which look like real values.
    this.bind(div, { draggable: undefined, translate: undefined });

    assert.false(div.hasAttribute('draggable'));
    assert.false(div.hasAttribute('translate'));
  });

  test('should still assign a component prop set to null', function (this: Context, assert) {
    const div = document.createElement('div');

    // Passing `@spinner={{null}}` to `IonLoading` means no spinner, while `undefined` gets the mode default.
    this.bind(div, { spinner: null });

    assert.strictEqual((div as unknown as { spinner: unknown }).spinner, null);
  });

  test('should not remove the attribute of a component prop set to null', function (this: Context, assert) {
    // Adapted: React's wrapper writes a string prop as an attribute too; ionBind only assigns the property (args are
    // properties, DESIGN 4.1). The attribute here is the one the markup (or Stencil's reflection) put there.
    const div = document.createElement('div');
    div.setAttribute('spinner', 'bubbles');
    this.bind(div, { spinner: 'bubbles' });

    this.bind(div, { spinner: null });

    assert.strictEqual(div.getAttribute('spinner'), 'bubbles');
    assert.strictEqual((div as unknown as { spinner: unknown }).spinner, null);
  });
});
