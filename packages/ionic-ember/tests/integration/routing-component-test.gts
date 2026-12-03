import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, rerender, triggerEvent } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { getOwner } from '@ember/owner';
import IonButton from '#src/components/routing/ion-button.gts';
import IonItem from '#src/components/routing/ion-item.gts';
import {
  defaultNavContext,
  setNavContext,
  type NavContextState,
} from '#src/nav/nav-context.ts';
import { hydrated, ionReady } from '../helpers/wait-for-ion.ts';

class State {
  @tracked disabled = false;
  @tracked label = 'a';
}

function fakeNav(calls: unknown[][]): NavContextState {
  return {
    ...defaultNavContext,
    hasIonicRouter: () => true,
    navigate: (...args: unknown[]) => calls.push(args),
    resolveHref: (t) => `/resolved/${t.route}/${(t.models ?? []).join('/')}`,
  };
}

module(
  'Integration | routing components | createRoutingComponent boolean attributes',
  function (hooks) {
    setupRenderingTest(hooks);

    test('should not leave a disabled="false" attribute when disabled={false}', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IonButton @disabled={{false}}>B</IonButton>
        </template>,
      );
      const el = await hydrated(this.element.querySelector('ion-button'));
      assert.false(el.hasAttribute('disabled'));
      assert.false(el.disabled);
    });

    test('should preserve aria-* attributes set to false (meaningful, not boolean attributes)', async function (this: RenderingTestContext, assert) {
      // ion-button moves aria-* from the host to its inner <button>; the value must arrive there unchanged.
      await render(
        <template>
          <IonButton aria-expanded="false">B</IonButton>
        </template>,
      );
      const el = await hydrated(this.element.querySelector('ion-button'));
      const inner = el.shadowRoot!.querySelector('button')!;
      assert.strictEqual(inner.getAttribute('aria-expanded'), 'false');
    });

    test('should preserve enumerated attributes set to false (e.g. draggable)', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IonButton draggable="false">B</IonButton>
        </template>,
      );
      const el = await hydrated(this.element.querySelector('ion-button'));
      assert.strictEqual(el.getAttribute('draggable'), 'false');
    });

    test('should preserve camelCased enumerated attributes set to false (e.g. spellCheck)', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IonButton spellcheck="false">B</IonButton>
        </template>,
      );
      const el = await hydrated(this.element.querySelector('ion-button'));
      assert.strictEqual(el.getAttribute('spellcheck'), 'false');
    });

    test('should keep the disabled attribute when disabled={true}', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IonButton @disabled={{true}}>B</IonButton>
        </template>,
      );
      const el = await hydrated(this.element.querySelector('ion-button'));
      assert.true(el.disabled);
      assert.true(el.hasAttribute('disabled'), 'Stencil reflects disabled');
    });

    test('should disable the element when toggling disabled false -> true', async function (this: RenderingTestContext, assert) {
      const s = new State();
      await render(
        <template>
          <IonButton @disabled={{s.disabled}}>B</IonButton>
        </template>,
      );
      const el = await hydrated(this.element.querySelector('ion-button'));
      s.disabled = true;
      await rerender();
      assert.true(el.disabled);
    });

    test('should drop the attribute when toggling disabled true -> false', async function (this: RenderingTestContext, assert) {
      const s = new State();
      s.disabled = true;
      await render(
        <template>
          <IonButton @disabled={{s.disabled}}>B</IonButton>
        </template>,
      );
      const el = await hydrated(this.element.querySelector('ion-button'));
      s.disabled = false;
      await rerender();
      await ionReady(el); // Stencil reflects the attribute on its next render
      assert.false(el.disabled);
      assert.false(el.hasAttribute('disabled'));
    });

    test('should not re-add disabled="false" after an unrelated re-render', async function (this: RenderingTestContext, assert) {
      const s = new State();
      await render(
        <template>
          <IonButton
            @disabled={{s.disabled}}
            data-label={{s.label}}
          >B</IonButton>
        </template>,
      );
      const el = await hydrated(this.element.querySelector('ion-button'));
      s.label = 'b';
      await rerender();
      assert.false(el.hasAttribute('disabled'));
    });
  },
);

module('Integration | routing components | routerLink', function (hooks) {
  setupRenderingTest(hooks);

  test('@routerLink becomes href and a click navigates through the nav context', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    setNavContext(getOwner(this)!, fakeNav(calls));
    await render(
      <template>
        <IonItem
          @routerLink="/details"
          @routerDirection="forward"
          @button={{true}}
        >Go</IonItem>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-item'));
    assert.strictEqual(el.href, '/details');
    await click(el);
    assert.deepEqual(
      calls.map((c) => c.slice(0, 2)),
      [['/details', 'forward']],
    );
  });

  test('@route resolves an href with the nav context', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    setNavContext(getOwner(this)!, fakeNav(calls));
    await render(
      <template>
        <IonButton @route="item" @model={{7}}>Go</IonButton>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-button'));
    assert.strictEqual(el.href, '/resolved/item/7');
    await click(el);
    assert.strictEqual(calls[0]![0], '/resolved/item/7');
  });

  test('modifier-key clicks are left to the browser', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    setNavContext(getOwner(this)!, fakeNav(calls));
    await render(
      <template>
        <IonButton @routerLink="/x">Go</IonButton>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-button'));
    for (const key of ['metaKey', 'ctrlKey', 'shiftKey']) {
      el.addEventListener('click', (e) => e.preventDefault(), { once: true }); // keep the test page in place
      await triggerEvent(el, 'click', { [key]: true });
    }
    assert.strictEqual(calls.length, 0);
  });

  test("the caller's click handler runs first and can prevent navigation", async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    const order: string[] = [];
    setNavContext(getOwner(this)!, fakeNav(calls));
    const prevent = (e: Event) => {
      order.push('caller');
      e.preventDefault();
    };
    await render(
      <template>
        <IonButton @routerLink="/x" {{on "click" prevent}}>Go</IonButton>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-button'));
    await click(el);
    assert.deepEqual(order, ['caller']);
    assert.strictEqual(calls.length, 0, 'defaultPrevented stops navigation');
  });

  test('a relative @routerLink resolves against where the element is rendered', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    const froms: Element[] = [];
    setNavContext(getOwner(this)!, {
      ...fakeNav(calls),
      resolveRelative: (to, from) => {
        froms.push(from);
        return `/${from.closest('[data-route]')!.getAttribute('data-route')}/${to}`;
      },
    });
    await render(
      <template>
        <div data-route="tabs/tab1"><IonItem
            @routerLink="page-a"
            @button={{true}}
          >Go</IonItem></div>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-item'));
    assert.strictEqual(el.href, '/tabs/tab1/page-a');
    assert.true(froms.includes(el), 'resolved from the element');
    await click(el);
    assert.strictEqual(calls[0]![0], '/tabs/tab1/page-a');
  });

  test('an absolute @routerLink is not resolved', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    let resolved = 0;
    setNavContext(getOwner(this)!, {
      ...fakeNav(calls),
      resolveRelative: (to) => {
        resolved++;
        return to;
      },
    });
    await render(
      <template>
        <IonButton @routerLink="/abs">Go</IonButton><IonButton
          @routerLink="https://example.com"
        >Out</IonButton>
      </template>,
    );
    await click(await hydrated(this.element.querySelector('ion-button')));
    assert.strictEqual(resolved, 0);
    assert.strictEqual(calls[0]![0], '/abs');
  });

  test('without resolveRelative a relative @routerLink is passed on as is', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    setNavContext(getOwner(this)!, fakeNav(calls));
    await render(
      <template>
        <IonButton @routerLink="page-a">Go</IonButton>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-button'));
    assert.strictEqual(el.href, 'page-a');
    await click(el);
    assert.strictEqual(calls[0]![0], 'page-a');
  });

  test('without routerLink a click does nothing special', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    setNavContext(getOwner(this)!, fakeNav(calls));
    await render(
      <template>
        <IonButton>Plain</IonButton>
      </template>,
    );
    const el = await hydrated(this.element.querySelector('ion-button'));
    await click(el);
    assert.strictEqual(calls.length, 0);
    assert.strictEqual(el.href, undefined);
  });
});
