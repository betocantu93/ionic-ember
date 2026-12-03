import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { destroy } from '@ember/destroyable';
import { useBackButton } from '#src/hooks/use-back-button.ts';
import { useKeyboard } from '#src/hooks/use-keyboard.ts';

type Registered = [number, (next: () => void) => unknown];

function fireBackButton(): Registered[] {
  const registered: Registered[] = [];
  document.dispatchEvent(
    new CustomEvent('ionBackButton', {
      detail: {
        register: (priority: number, handler: Registered[1]) =>
          registered.push([priority, handler]),
      },
    }),
  );
  return registered;
}

module('Unit | useBackButton', function () {
  test('registers the handler at its priority on ionBackButton', function (assert) {
    const context = {};
    const calls: string[] = [];
    useBackButton(context, 10, (next) => {
      calls.push('handler');
      next();
      return null;
    });
    const registered = fireBackButton();
    assert.strictEqual(registered.length, 1);
    assert.strictEqual(registered[0]![0], 10);
    let nextCalled = false;
    const result = registered[0]![1](() => (nextCalled = true));
    assert.deepEqual(calls, ['handler']);
    assert.true(nextCalled, 'processNextHandler is passed through');
    assert.strictEqual(result, undefined, 'null becomes undefined, as in Vue');
    destroy(context);
  });

  test('unregister() and destroying the context stop it', async function (assert) {
    const a = {};
    const b = {};
    const first = useBackButton(a, 1, () => undefined);
    useBackButton(b, 2, () => undefined);
    first.unregister();
    assert.deepEqual(
      fireBackButton().map(([p]) => p),
      [2],
    );
    destroy(b);
    await settled(); // destructors run in the run loop
    assert.deepEqual(fireBackButton(), []);
    destroy(a);
  });
});

module('Unit | useKeyboard', function (hooks) {
  setupRenderingTest(hooks);

  test('tracks ionKeyboardDidShow / ionKeyboardDidHide until the context is destroyed', async function (this: RenderingTestContext, assert) {
    const context = {};
    const keyboard = useKeyboard(context);
    await render(
      <template>
        <p id="kb">{{if keyboard.isOpen "open" "closed"}}
          {{keyboard.keyboardHeight}}</p>
      </template>,
    );
    assert.dom('#kb').hasText('closed 0');

    window.dispatchEvent(
      new CustomEvent('ionKeyboardDidShow', {
        detail: { keyboardHeight: 300 },
      }),
    );
    await settled();
    assert.dom('#kb').hasText('open 300');

    window.dispatchEvent(new CustomEvent('ionKeyboardDidHide'));
    await settled();
    assert.dom('#kb').hasText('closed 0');

    destroy(context);
    await settled(); // destructors run in the run loop
    window.dispatchEvent(
      new CustomEvent('ionKeyboardDidShow', {
        detail: { keyboardHeight: 200 },
      }),
    );
    await settled();
    assert.dom('#kb').hasText('closed 0', 'no longer listening');
  });

  test('unregister() stops listening', function (assert) {
    const context = {};
    const keyboard = useKeyboard(context);
    keyboard.unregister();
    window.dispatchEvent(
      new CustomEvent('ionKeyboardDidShow', {
        detail: { keyboardHeight: 100 },
      }),
    );
    assert.false(keyboard.isOpen);
    destroy(context);
  });
});
