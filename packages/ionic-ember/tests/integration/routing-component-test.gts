import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, rerender, triggerEvent } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { getOwner } from '@ember/owner';
import IonButton from '#src/components/routing/ion-button.gts';
import IonItem from '#src/components/routing/ion-item.gts';
import IonBreadcrumb from '#src/components/routing/ion-breadcrumb.gts';
import { IonBreadcrumbs } from '#src/index.ts';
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

/**
 * @ionic/react's `createRoutingComponent` writes JSX props both as attributes and as properties. Here a prop is either
 * an `@arg` (assigned as a property by `ionBind`; core reflects `disabled`) or an attribute through `...attributes`,
 * so the `disabled` cases run both spellings on a real `IonButton`. Native attributes (`draggable`, `spellcheck`) are
 * written the Ember way, through `...attributes`.
 */
module(
  'routing-component | createRoutingComponent boolean attributes',
  function (hooks) {
    setupRenderingTest(hooks);

    async function renderButtons(this: RenderingTestContext, s: State) {
      await render(
        <template>
          <IonButton
            id="arg"
            @disabled={{s.disabled}}
            data-label={{s.label}}
          >B</IonButton>
          <IonButton
            id="attr"
            disabled={{s.disabled}}
            data-label={{s.label}}
          >B</IonButton>
        </template>,
      );
      const els = Array.from(
        this.element.querySelectorAll<HTMLIonButtonElement>('ion-button'),
      );
      for (const el of els) {
        await hydrated(el);
        await ionReady(el);
      }
      return els;
    }

    test('should not leave a disabled="false" attribute when disabled={false}', async function (this: RenderingTestContext, assert) {
      const s = new State();
      const els = await renderButtons.call(this, s);

      for (const el of els) {
        assert.false(el.hasAttribute('disabled'), el.id);
        assert.false(el.disabled, el.id);
      }
    });

    test('should preserve aria-* attributes set to false (meaningful, not boolean attributes)', async function (this: RenderingTestContext, assert) {
      // Glimmer drops an attribute bound to `{{false}}` on any element, so the false value is the string "false".
      // ion-button moves aria-* from the host to its inner <button>; the value must arrive there unchanged.
      await render(
        <template>
          <IonButton aria-expanded="false">B</IonButton>
        </template>,
      );
      const el = await hydrated(this.element.querySelector('ion-button'));
      const inner = el.shadowRoot!.querySelector('button')!;

      // aria-expanded="false" means "collapsed", distinct from the attribute being absent.
      assert.strictEqual(inner.getAttribute('aria-expanded'), 'false');
    });

    test('should preserve enumerated attributes set to false (e.g. draggable)', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IonButton draggable={{false}}>B</IonButton>
        </template>,
      );

      const el = await hydrated(this.element.querySelector('ion-button'));

      // draggable="false" explicitly disables dragging, distinct from absence.
      assert.strictEqual(el.getAttribute('draggable'), 'false');
    });

    test('should preserve camelCased enumerated attributes set to false (e.g. spellCheck)', async function (this: RenderingTestContext, assert) {
      // The DOM property is `spellcheck` and reflects to `spellcheck`; React's `spell-check` is its wrapper
      // dash-casing the JSX name `spellCheck`. spellcheck="false" is meaningful and must survive.
      await render(
        <template>
          <IonButton spellcheck={{false}}>B</IonButton>
        </template>,
      );

      const el = await hydrated(this.element.querySelector('ion-button'));

      assert.strictEqual(el.getAttribute('spellcheck'), 'false');
    });

    test('should keep the disabled attribute when disabled={true}', async function (this: RenderingTestContext, assert) {
      const s = new State();
      s.disabled = true;
      const els = await renderButtons.call(this, s);

      for (const el of els) {
        assert.true(el.disabled, el.id);
        assert.true(el.hasAttribute('disabled'), el.id);
      }
    });

    test('should disable the element when toggling disabled false -> true', async function (this: RenderingTestContext, assert) {
      const s = new State();
      const els = await renderButtons.call(this, s);
      for (const el of els) assert.false(el.hasAttribute('disabled'), el.id);

      s.disabled = true;
      await rerender();
      for (const el of els) await ionReady(el); // Stencil reflects the attribute on its next render

      for (const el of els) {
        assert.true(el.disabled, el.id);
        assert.true(el.hasAttribute('disabled'), el.id);
      }
    });

    test('should drop the attribute when toggling disabled true -> false', async function (this: RenderingTestContext, assert) {
      const s = new State();
      s.disabled = true;
      const els = await renderButtons.call(this, s);

      s.disabled = false;
      await rerender();
      for (const el of els) await ionReady(el);

      for (const el of els) {
        assert.false(el.disabled, el.id);
        assert.false(el.hasAttribute('disabled'), el.id);
      }
    });

    test('should not re-add disabled="false" after an unrelated re-render', async function (this: RenderingTestContext, assert) {
      const s = new State();
      const els = await renderButtons.call(this, s);

      s.label = 'b';
      await rerender();
      for (const el of els) await ionReady(el);

      for (const el of els) {
        assert.strictEqual(
          el.getAttribute('data-label'),
          'b',
          'it re-rendered',
        );
        assert.false(el.hasAttribute('disabled'), el.id);
      }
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

module(
  'routing-component | IonBreadcrumb collapsed indicator',
  function (hooks) {
    setupRenderingTest(hooks);

    test('a click on the collapsed indicator expands the trail without following the hidden link', async function (this: RenderingTestContext, assert) {
      const calls: unknown[][] = [];
      setNavContext(getOwner(this)!, fakeNav(calls));
      const expanded: string[] = [];
      const onCollapsedClick = () => expanded.push('collapsed');

      await render(
        <template>
          <IonBreadcrumbs
            @maxItems={{3}}
            @onIonCollapsedClick={{onCollapsedClick}}
          >
            <IonBreadcrumb @routerLink="/a">A</IonBreadcrumb>
            <IonBreadcrumb @routerLink="/b">B</IonBreadcrumb>
            <IonBreadcrumb @routerLink="/c">C</IonBreadcrumb>
            <IonBreadcrumb @routerLink="/d">D</IonBreadcrumb>
            <IonBreadcrumb>E</IonBreadcrumb>
          </IonBreadcrumbs>
        </template>,
      );
      const crumbs = Array.from(
        this.element.querySelectorAll<HTMLIonBreadcrumbElement>(
          'ion-breadcrumb',
        ),
      );
      for (const el of crumbs) await hydrated(el);
      await ionReady(this.element.querySelector('ion-breadcrumbs')!);

      const indicator = crumbs
        .map((el) =>
          el.shadowRoot?.querySelector<HTMLElement>(
            '[part="collapsed-indicator"]',
          ),
        )
        .find(Boolean);
      assert.ok(indicator, 'one breadcrumb shows the collapsed indicator');
      indicator!.click();
      await rerender();

      assert.deepEqual(calls, [], 'no navigation');
      assert.deepEqual(expanded, ['collapsed'], 'ionCollapsedClick fired');

      await click(crumbs[3]!);
      assert.deepEqual(
        calls.map((c) => c[0]),
        ['/d'],
        'a click on a breadcrumb itself still navigates',
      );
    });
  },
);

module('routing-component | href shown by the browser', function (hooks) {
  setupRenderingTest(hooks);

  test('the href is formatted by the router (rootURL, hash) while navigation uses the app URL', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    setNavContext(getOwner(this)!, {
      ...fakeNav(calls),
      formatHref: (url: string) => `#${url}`,
    });

    await render(
      <template>
        <IonItem id="link" @routerLink="/items/2">Item</IonItem>
        <IonItem id="route" @route="item" @model="3">Route</IonItem>
        <IonItem id="plain" @href="https://example.com/x">Plain</IonItem>
      </template>,
    );
    await rerender();

    const href = (id: string) =>
      this.element.querySelector<HTMLIonItemElement>(`#${id}`)!.href;
    assert.strictEqual(href('link'), '#/items/2');
    assert.strictEqual(href('route'), '#/resolved/item/3');
    assert.strictEqual(
      href('plain'),
      'https://example.com/x',
      '@href is never formatted',
    );

    await click('#link');
    assert.deepEqual(
      calls.map((c) => c[0]),
      ['/items/2'],
      'navigation gets the app URL',
    );
  });
});
