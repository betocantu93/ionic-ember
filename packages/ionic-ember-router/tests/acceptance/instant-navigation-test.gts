/**
 * A navigation does not wait for Ember's model hooks to start moving pages (ROUTER-REQUIREMENTS.md R6 and R13):
 * back to a mounted view animates at once, and a push whose model is slow shows the route's loading substate as
 * the entering page, replaced by the real page without a second animation.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import {
  visit,
  click,
  currentURL,
  settled,
  waitUntil,
} from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import Route from '@ember/routing/route';
import type Transition from '@ember/routing/transition';
import type { TOC } from '@ember/component/template-only';
import {
  IonApp,
  IonPage,
  IonContent,
  IonButton,
  IonBackButton,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { setupRoutes, ionRouter, pages, visiblePages } from '../helpers/app.ts';

const log: string[] = [];
const record = (name: string) => (e: Event) => log.push(`${name}:${e.type}`);
let loadingRenders = 0;
const countRender = () => {
  loadingRenders++;
  return '';
};

/** Model promises the test resolves by hand, per item id. */
const gates = new Map<string, { promise: Promise<void>; open(): void }>();
function gate(id: string) {
  let open!: () => void;
  const promise = new Promise<void>((resolve) => (open = resolve));
  gates.set(id, { promise, open });
}

const Application = <template>
  <IonApp><IonRouterOutlet /></IonApp>
</template>;

const Home = <template>
  <IonPage
    id="home"
    @onIonViewWillLeave={{record "home"}}
    @onIonViewDidLeave={{record "home"}}
    @onIonViewWillEnter={{record "home"}}
    @onIonViewDidEnter={{record "home"}}
  >
    <IonContent>
      <IonButton id="to-item-1" @routerLink="/item/1">Item 1</IonButton>
    </IonContent>
  </IonPage>
</template>;

const Item: TOC<{ Args: { model: { id: string } } }> = <template>
  <IonPage
    class="item-page"
    data-id={{@model.id}}
    @onIonViewWillEnter={{record (concat "item" @model.id)}}
    @onIonViewDidEnter={{record (concat "item" @model.id)}}
  >
    <IonContent>
      <IonBackButton class="back" @defaultHref="/" />
      <IonButton class="next" @routerLink="/item/2">Next</IonButton>
    </IonContent>
  </IonPage>
</template>;

function concat(...parts: unknown[]) {
  return parts.join('');
}

const ItemLoading = <template>
  <IonPage id="item-loading" @onIonViewWillEnter={{record "loading"}}>
    {{countRender}}
    <IonContent>Loading…</IonContent>
  </IonPage>
</template>;

class ItemRoute extends Route {
  async model(params: { id: string }) {
    await gates.get(params.id)?.promise;
    return { id: params.id };
  }
}

function setup(
  context: TestContext,
  withLoading = true,
  emberSubstates = true,
) {
  log.length = 0;
  loadingRenders = 0;
  gates.clear();
  setupRoutes(
    context,
    function () {
      this.route('item', { path: '/item/:id' });
    },
    {
      'template:application': Application,
      'template:index': Home,
      'template:item': Item,
      'route:item': ItemRoute,
      ...(withLoading ? { 'template:item_loading': ItemLoading } : {}),
    },
    { emberSubstates },
  );
}

const isVisible = (selector: string) => {
  const el = document.querySelector<HTMLElement>(selector);
  return (
    !!el &&
    !el.classList.contains('ion-page-hidden') &&
    !el.classList.contains('ion-page-invisible')
  );
};
const isHidden = (selector: string) =>
  !!document.querySelector(selector)?.classList.contains('ion-page-hidden');

// Each module runs twice: with Ember's substate routes (a resolver that sets `moduleBasedResolver`, such as Ember's
// own since 7.2) and without them (ember-strict-application-resolver 0.1.1), where the router finds the loading
// template by name.
for (const emberSubstates of [true, false]) {
  const suffix = emberSubstates ? '' : ' (no Ember substates)';

  module(`Acceptance | instant navigation | push${suffix}`, function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setup(this, true, emberSubstates);
    });

    test('a slow model shows the loading substate as the entering page, then the real page', async function (assert) {
      await visit('/');
      gate('1');
      log.length = 0;
      const navigation = click('#to-item-1');

      await waitUntil(() => isVisible('#item-loading') && isHidden('#home'));
      assert.strictEqual(currentURL(), '/', 'Ember has not finished');
      assert.deepEqual(
        log
          .filter((e) => e.startsWith('home') || e.startsWith('loading'))
          .sort(),
        [
          'home:ionViewDidLeave',
          'home:ionViewWillLeave',
          'loading:ionViewWillEnter',
        ],
        'the current page left when the loading page entered',
      );

      gates.get('1')!.open();
      await navigation;
      await settled();
      assert.strictEqual(currentURL(), '/item/1');
      assert.dom('#item-loading').doesNotExist('the loading view is gone');
      assert.deepEqual(
        visiblePages().map((p) => p.dataset['id'] ?? p.id),
        ['1'],
      );
      assert.dom('#home').hasClass('ion-page-hidden');
      assert.deepEqual(
        log.filter((e) => e.startsWith('item')),
        ['item1:ionViewWillEnter', 'item1:ionViewDidEnter'],
      );
      assert.true(
        ionRouter(this).canGoBack(),
        'the loading page is no stack entry',
      );

      await click('.item-page[data-id="1"] .back');
      assert.strictEqual(currentURL(), '/');
      assert.deepEqual(
        visiblePages().map((p) => p.id),
        ['home'],
      );
    });

    test('a fast model never renders the loading page', async function (assert) {
      await visit('/');
      await click('#to-item-1');
      assert.strictEqual(currentURL(), '/item/1');
      assert.strictEqual(loadingRenders, 0);
      assert.strictEqual(pages().length, 2);
    });

    test('an aborted navigation takes the loading page back out', async function (assert) {
      await visit('/');
      gate('1');
      let pending: Transition | undefined;
      const router = this.owner.lookup('service:router');
      const capture = (t: Transition) => (pending ??= t);
      router.on('routeWillChange', capture);
      const navigation = click('#to-item-1');
      await waitUntil(() => isVisible('#item-loading') && isHidden('#home'));
      router.off('routeWillChange', capture);

      pending!.abort();
      gates.get('1')!.open();
      await navigation;
      await settled();
      assert.strictEqual(currentURL(), '/');
      assert.dom('#item-loading').doesNotExist();
      assert.deepEqual(
        visiblePages().map((p) => p.id),
        ['home'],
      );
      assert.strictEqual(pages().length, 1);
    });
  });

  module(
    `Acceptance | instant navigation | back on a loading page${suffix}`,
    function (hooks) {
      setupApplicationTest(hooks);
      hooks.beforeEach(function (this: TestContext) {
        setup(this, true, emberSubstates);
      });

      test('cancels the navigation and animates back', async function (assert) {
        await visit('/');
        gate('1');
        const navigation = click('#to-item-1');
        await waitUntil(() => isVisible('#item-loading') && isHidden('#home'));
        ionRouter(this).goBack();
        await waitUntil(() => !document.querySelector('#item-loading'));
        assert.strictEqual(currentURL(), '/');
        assert.deepEqual(
          visiblePages().map((p) => p.id),
          ['home'],
        );
        gates.get('1')!.open();
        await navigation;
        await settled();
        assert.strictEqual(
          currentURL(),
          '/',
          'the aborted navigation does not come back',
        );
        assert.strictEqual(pages().length, 1);
      });
    },
  );

  module(
    `Acceptance | instant navigation | traversal to an unmounted page${suffix}`,
    function (hooks) {
      setupApplicationTest(hooks);
      hooks.beforeEach(function (this: TestContext) {
        setup(this, true, emberSubstates);
      });

      test('browser forward shows the loading page; back on it cancels the traversal', async function (assert) {
        await visit('/');
        await click('#to-item-1');
        await click('.item-page[data-id="1"] .back');
        assert
          .dom('.item-page')
          .doesNotExist('a page with params is unmounted on pop');

        gate('1');
        const router = ionRouter(this);
        router.history.go(1);
        await waitUntil(() => isVisible('#item-loading') && isHidden('#home'));
        router.goBack();
        await waitUntil(() => !document.querySelector('#item-loading'));
        gates.get('1')!.open();
        await settled();
        assert.strictEqual(currentURL(), '/');
        assert.deepEqual(
          visiblePages().map((p) => p.id),
          ['home'],
        );

        gates.clear();
        await click('#to-item-1');
        assert.strictEqual(currentURL(), '/item/1');
        assert.strictEqual(
          router.routeInfo.routeAction,
          'push',
          'the next navigation is read as a push',
        );
        assert.deepEqual(
          visiblePages().map((p) => p.dataset['id']),
          ['1'],
        );
      });
    },
  );

  module(`Acceptance | instant navigation | back${suffix}`, function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setup(this, true, emberSubstates);
    });

    test('back to a mounted page animates before its model hook resolves', async function (assert) {
      await visit('/item/1');
      await click('.item-page[data-id="1"] .next');
      assert.strictEqual(currentURL(), '/item/2');

      gate('1');
      log.length = 0;
      const navigation = click('.item-page[data-id="2"] .back');
      await waitUntil(
        () =>
          isVisible('.item-page[data-id="1"]') &&
          isHidden('.item-page[data-id="2"]'),
      );
      assert
        .dom('#item-loading')
        .doesNotExist('no loading page for a view that exists');
      assert.deepEqual(log, [
        'item1:ionViewWillEnter',
        'item1:ionViewDidEnter',
      ]);

      gates.get('1')!.open();
      await navigation;
      await settled();
      assert.strictEqual(currentURL(), '/item/1');
      assert
        .dom('.item-page')
        .exists(
          { count: 1 },
          'the page with params is unmounted after the pop',
        );
      assert.deepEqual(
        log,
        ['item1:ionViewWillEnter', 'item1:ionViewDidEnter'],
        'no second enter',
      );
      assert.false(ionRouter(this).canGoBack());
    });

    test('an aborted back animates to the page it left', async function (assert) {
      await visit('/item/1');
      await click('.item-page[data-id="1"] .next');
      gate('1');
      let pending: Transition | undefined;
      const router = this.owner.lookup('service:router');
      const capture = (t: Transition) => (pending ??= t);
      router.on('routeWillChange', capture);
      const navigation = click('.item-page[data-id="2"] .back');
      await waitUntil(() => isVisible('.item-page[data-id="1"]'));
      router.off('routeWillChange', capture);

      pending!.abort();
      gates.get('1')!.open();
      await navigation;
      await settled();
      assert.strictEqual(currentURL(), '/item/2');
      assert.deepEqual(
        visiblePages().map((p) => p.dataset['id']),
        ['2'],
      );
      assert.dom('.item-page[data-id="1"]').hasClass('ion-page-hidden');
      assert.true(ionRouter(this).canGoBack());
    });

    test('browser back (memory history) does not wait either', async function (assert) {
      await visit('/item/1');
      await click('.item-page[data-id="1"] .next');
      gate('1');
      ionRouter(this).history.go(-1);
      await waitUntil(() => isVisible('.item-page[data-id="1"]'));
      assert.true(isHidden('.item-page[data-id="2"]'));
      gates.get('1')!.open();
      await settled();
      assert.strictEqual(currentURL(), '/item/1');
      assert.deepEqual(
        visiblePages().map((p) => p.dataset['id']),
        ['1'],
      );
    });
  });

  module(
    `Acceptance | instant navigation | no loading template${suffix}`,
    function (hooks) {
      setupApplicationTest(hooks);
      hooks.beforeEach(function (this: TestContext) {
        setup(this, false, emberSubstates);
      });

      test('without a loading substate the push waits for the model, as before', async function (assert) {
        await visit('/');
        gate('1');
        const navigation = click('#to-item-1');
        await new Promise((resolve) => setTimeout(resolve, 50));
        assert.deepEqual(
          visiblePages().map((p) => p.id),
          ['home'],
        );
        gates.get('1')!.open();
        await navigation;
        assert.deepEqual(
          visiblePages().map((p) => p.dataset['id']),
          ['1'],
        );
      });
    },
  );
}
