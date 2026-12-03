import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL, settled } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import Route from '@ember/routing/route';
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

const Application = <template>
  <IonApp><IonRouterOutlet /></IonApp>
</template>;

const Home = <template>
  <IonPage
    id="home"
    @onIonViewWillEnter={{record "home"}}
    @onIonViewDidEnter={{record "home"}}
    @onIonViewWillLeave={{record "home"}}
    @onIonViewDidLeave={{record "home"}}
  >
    <IonContent>
      <IonButton id="to-page2" @routerLink="/page2">Page 2</IonButton>
      <IonButton id="to-item-1" @route="item" @model="1">Item 1</IonButton>
    </IonContent>
  </IonPage>
</template>;

const Page2 = <template>
  <IonPage
    id="page2"
    @onIonViewWillEnter={{record "page2"}}
    @onIonViewDidEnter={{record "page2"}}
    @onIonViewWillLeave={{record "page2"}}
    @onIonViewDidLeave={{record "page2"}}
  >
    <IonContent>
      <IonBackButton id="back" @defaultHref="/" />
      <IonButton id="to-page3" @routerLink="/page3">Page 3</IonButton>
      <IonButton
        id="root-home"
        @routerLink="/"
        @routerDirection="root"
      >Root</IonButton>
    </IonContent>
  </IonPage>
</template>;

const Page3 = <template>
  <IonPage id="page3"><IonContent><IonBackButton
        id="back3"
        @defaultHref="/"
      /></IonContent></IonPage>
</template>;

const Item: TOC<{ Args: { model: { id: string } } }> = <template>
  <IonPage class="item-page" data-id={{@model.id}}>
    <IonContent>
      <span class="item-title">Item {{@model.id}}</span>
      <IonButton class="next" @route="item" @model="2">Next</IonButton>
    </IonContent>
  </IonPage>
</template>;

class ItemRoute extends Route {
  model(params: { id: string }) {
    return { id: params.id };
  }
}

function setup(context: TestContext) {
  log.length = 0;
  setupRoutes(
    context,
    function () {
      this.route('page2');
      this.route('page3');
      this.route('item', { path: '/item/:id' });
    },
    {
      'template:application': Application,
      'template:index': Home,
      'template:page2': Page2,
      'template:page3': Page3,
      'template:item': Item,
      'route:item': ItemRoute,
    },
  );
}

module('Acceptance | IonRouterOutlet | stack', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setup(this);
  });

  test('renders the first page and reveals it', async function (assert) {
    await visit('/');
    assert.strictEqual(pages().length, 1);
    assert
      .dom('#home')
      .exists()
      .hasClass('ion-page')
      .doesNotHaveClass('ion-page-invisible');
    assert.deepEqual(log, ['home:ionViewWillEnter', 'home:ionViewDidEnter']);
  });

  test('a routerLink pushes a page and keeps the previous one hidden', async function (assert) {
    await visit('/');
    log.length = 0;
    await click('#to-page2');
    assert.strictEqual(currentURL(), '/page2');
    assert.strictEqual(pages().length, 2, 'both pages are mounted');
    assert
      .dom('#home')
      .hasClass('ion-page-hidden')
      .hasAttribute('aria-hidden', 'true');
    assert.deepEqual(
      visiblePages().map((p) => p.id),
      ['page2'],
    );
    assert.deepEqual(log.slice().sort(), [
      'home:ionViewDidLeave',
      'home:ionViewWillLeave',
      'page2:ionViewDidEnter',
      'page2:ionViewWillEnter',
    ]);
    assert.dom('#page2').hasClass('can-go-back');
  });

  test('IonBackButton goes back and keeps the leaving page hidden until the next push', async function (assert) {
    await visit('/');
    await click('#to-page2');
    log.length = 0;
    await click('#back');
    assert.strictEqual(currentURL(), '/');
    // @ionic/react-router keeps a leaf page without params mounted on pop, for browser forward.
    assert.deepEqual(
      pages().map((p) => p.id),
      ['home', 'page2'],
    );
    assert.dom('#page2').hasClass('ion-page-hidden');
    assert.dom('#home').doesNotHaveClass('ion-page-hidden');
    assert.deepEqual(log.slice().sort(), [
      'home:ionViewDidEnter',
      'home:ionViewWillEnter',
      'page2:ionViewDidLeave',
      'page2:ionViewWillLeave',
    ]);
  });

  test('IonBackButton without history uses defaultHref', async function (assert) {
    await visit('/page2');
    assert.false(ionRouter(this).canGoBack());
    await click('#back');
    assert.strictEqual(currentURL(), '/');
    assert.deepEqual(
      visiblePages().map((p) => p.id),
      ['home'],
    );
  });

  test('the same route with different params is two views, each with its model', async function (assert) {
    await visit('/item/1');
    await click('.item-page[data-id="1"] .next');
    assert.strictEqual(currentURL(), '/item/2');
    assert.dom('.item-page').exists({ count: 2 });
    assert.dom('.item-page[data-id="1"] .item-title').hasText('Item 1');
    assert.dom('.item-page[data-id="2"] .item-title').hasText('Item 2');
    assert.dom('.item-page[data-id="1"]').hasClass('ion-page-hidden');
  });

  test('@route + @model resolves an href', async function (assert) {
    await visit('/');
    assert.strictEqual(
      document.querySelector<HTMLIonButtonElement>('#to-item-1')?.href,
      '/item/1',
    );
    await click('#to-item-1');
    assert.strictEqual(currentURL(), '/item/1');
  });

  test('browser back (memory history) pops the page', async function (assert) {
    await visit('/');
    await click('#to-page2');
    await click('#to-page3');
    assert.strictEqual(pages().length, 3);
    ionRouter(this).history.go(-1);
    await settled();
    assert.strictEqual(currentURL(), '/page2');
    assert.deepEqual(
      pages().map((p) => p.id),
      ['home', 'page2', 'page3'],
      'page3 stays mounted (hidden) for browser forward',
    );
    assert.deepEqual(
      visiblePages().map((p) => p.id),
      ['page2'],
    );
    await click('#to-page3');
    assert.dom('#page3').exists({ count: 1 }, 'the kept page is reused');
    assert.deepEqual(
      visiblePages().map((p) => p.id),
      ['page3'],
    );
  });

  test('browser forward re-pushes the page', async function (assert) {
    await visit('/');
    await click('#to-page2');
    ionRouter(this).history.go(-1);
    await settled();
    ionRouter(this).history.go(1);
    await settled();
    assert.strictEqual(currentURL(), '/page2');
    assert.deepEqual(
      visiblePages().map((p) => p.id),
      ['page2'],
    );
    assert.strictEqual(ionRouter(this).routeInfo.routeDirection, 'forward');
  });

  test('routerDirection="root" unmounts every other page', async function (assert) {
    await visit('/');
    await click('#to-page2');
    await click('#root-home');
    assert.strictEqual(currentURL(), '/');
    assert.deepEqual(
      pages().map((p) => p.id),
      ['home'],
    );
  });

  test('navigateRoot replaces the history: no back after it', async function (assert) {
    await visit('/');
    await click('#to-page2');
    ionRouter(this).navigateRoot('/page3');
    await settled();
    assert.strictEqual(currentURL(), '/page3');
    assert.deepEqual(
      pages().map((p) => p.id),
      ['page3'],
    );
    assert.false(ionRouter(this).canGoBack());
  });

  test('push / replace / goBack through the service', async function (assert) {
    await visit('/');
    const router = ionRouter(this);
    router.push('/page2');
    await settled();
    assert.true(router.canGoBack());
    router.replace('/page3');
    await settled();
    assert.strictEqual(currentURL(), '/page3');
    assert.deepEqual(
      pages().map((p) => p.id),
      ['home', 'page3'],
      'the replaced page is unmounted',
    );
    router.goBack();
    await settled();
    assert.strictEqual(currentURL(), '/');
    assert.deepEqual(
      visiblePages().map((p) => p.id),
      ['home'],
    );
  });

  test('routeInfo tracks the navigation', async function (assert) {
    await visit('/');
    await click('#to-page2');
    const info = ionRouter(this).routeInfo;
    assert.strictEqual(info.pathname, '/page2');
    assert.strictEqual(info.routeAction, 'push');
    assert.strictEqual(info.routeDirection, 'forward');
    assert.strictEqual(info.lastPathname, '/');
    assert.strictEqual(info.pushedByRoute, '/');
    assert.strictEqual(info.routeName, 'page2');
  });
});
