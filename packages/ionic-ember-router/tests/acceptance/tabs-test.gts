import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL, settled } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  IonApp,
  IonPage,
  IonContent,
  IonButton,
  IonBackButton,
  IonTabs,
  IonTabBar,
  IonTabButton,
  IonLabel,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { setupRoutes, ionRouter, pages, visiblePages } from '../helpers/app.ts';
import {
  assertIonPageVisible,
  assertIonPageHidden,
  assertIonPageDoesNotExist,
  browserBack,
  ionBackClick,
  ionNav,
  ionTabClick,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { tabs } from '../helpers/react-app/tabs.gts';
import { routing } from '../helpers/react-app/routing.gts';

const log: string[] = [];
const record = (name: string) => (e: Event) => log.push(`${name}:${e.type}`);

const Application = <template>
  <IonApp><IonRouterOutlet id="root" /></IonApp>
</template>;

const Tabs = <template>
  <IonTabs id="tabs-page">
    <IonRouterOutlet id="tabs-outlet" />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="tab1" @href="/tabs/tab1"><IonLabel>Tab 1</IonLabel></IonTabButton>
      <IonTabButton @tab="tab2" @href="/tabs/tab2"><IonLabel>Tab 2</IonLabel></IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>;

const Tab1 = <template>
  <IonPage
    id="tab1"
    @onIonViewWillLeave={{record "tab1"}}
    @onIonViewWillEnter={{record "tab1"}}
  >
    <IonContent>
      <IonButton id="to-child" @routerLink="/tabs/tab1/child">Child</IonButton>
      <IonButton id="to-other" @routerLink="/other">Other</IonButton>
    </IonContent>
  </IonPage>
</template>;

const Tab1Child = <template>
  <IonPage id="tab1-child"><IonContent><IonBackButton
        id="child-back"
        @defaultHref="/tabs/tab1"
      /></IonContent></IonPage>
</template>;

const Tab2 = <template>
  <IonPage id="tab2"><IonContent>Tab 2</IonContent></IonPage>
</template>;

const Other = <template>
  <IonPage id="other"><IonContent><IonBackButton
        id="other-back"
        @defaultHref="/tabs/tab1"
      /></IonContent></IonPage>
</template>;

function setup(context: TestContext) {
  log.length = 0;
  setupRoutes(
    context,
    function () {
      this.route('tabs', function () {
        this.route('tab1');
        this.route('tab1-child', { path: 'tab1/child' });
        this.route('tab2');
      });
      this.route('other');
    },
    {
      'template:application': Application,
      'template:tabs': Tabs,
      'template:tabs/tab1': Tab1,
      'template:tabs/tab1-child': Tab1Child,
      'template:tabs/tab2': Tab2,
      'template:other': Other,
    },
  );
}

const tabButton = (tab: string) => `#tab-button-${tab}`;
/** IonTabs renders inside an IonPage wrapper (React's PageManager): name root pages by what they hold. */
const rootPageNames = (list: HTMLElement[]) =>
  list.map((p) => (p.querySelector(':scope > ion-tabs') ? 'tabs-page' : p.id));

module('Acceptance | IonRouterOutlet | routed tabs', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setup(this);
  });

  test('a nested outlet renders the child route inside the tabs page', async function (assert) {
    await visit('/tabs/tab1');
    assert.deepEqual(
      rootPageNames(visiblePages('#root')),
      ['tabs-page'],
      'the tabs page is the page of the root outlet',
    );
    assert.deepEqual(
      visiblePages('#tabs-outlet').map((p) => p.id),
      ['tab1'],
    );
    assert.dom(tabButton('tab1')).hasClass('tab-selected');
  });

  test('a tab button switches tabs and keeps the other tab mounted', async function (assert) {
    await visit('/tabs/tab1');
    await click(tabButton('tab2'));
    assert.strictEqual(currentURL(), '/tabs/tab2');
    assert.deepEqual(
      pages('#tabs-outlet').map((p) => p.id),
      ['tab1', 'tab2'],
    );
    assert.deepEqual(
      visiblePages('#tabs-outlet').map((p) => p.id),
      ['tab2'],
    );
    assert.strictEqual(
      pages('#root').length,
      1,
      'the root outlet did not transition',
    );
    assert.dom(tabButton('tab2')).hasClass('tab-selected');
    assert.strictEqual(ionRouter(this).routeInfo.tab, 'tab2');
  });

  test('going back to a tab restores its last page', async function (assert) {
    await visit('/tabs/tab1');
    await click('#to-child');
    assert.strictEqual(currentURL(), '/tabs/tab1/child');
    await click(tabButton('tab2'));
    await click(tabButton('tab1'));
    assert.strictEqual(
      currentURL(),
      '/tabs/tab1/child',
      'tab 1 opens where it was left',
    );
    assert.deepEqual(
      visiblePages('#tabs-outlet').map((p) => p.id),
      ['tab1-child'],
    );
  });

  test('clicking the active tab resets it to its root', async function (assert) {
    await visit('/tabs/tab1');
    await click('#to-child');
    await click(tabButton('tab1'));
    assert.strictEqual(currentURL(), '/tabs/tab1');
    assert.deepEqual(
      visiblePages('#tabs-outlet').map((p) => p.id),
      ['tab1'],
    );
  });

  test('back inside a tab pops the tab stack', async function (assert) {
    await visit('/tabs/tab1');
    await click('#to-child');
    await click('#child-back');
    assert.strictEqual(currentURL(), '/tabs/tab1');
    assert.deepEqual(
      visiblePages('#tabs-outlet').map((p) => p.id),
      ['tab1'],
    );
    // Kept hidden for browser forward (@ionic/react-router), until the next push.
    assert.dom('#tab1-child').hasClass('ion-page-hidden');
    await click('#to-child');
    assert.deepEqual(
      visiblePages('#tabs-outlet').map((p) => p.id),
      ['tab1-child'],
    );
    assert.dom('#tab1-child').exists({ count: 1 });
  });

  test('leaving the tabs keeps them alive; back shows the same tab', async function (assert) {
    await visit('/tabs/tab1');
    log.length = 0;
    await click('#to-other');
    assert.strictEqual(currentURL(), '/other');
    assert.deepEqual(rootPageNames(visiblePages('#root')), ['other']);
    assert
      .dom(document.querySelector('ion-tabs#tabs-page')?.parentElement)
      .hasClass('ion-page-hidden');
    assert
      .dom('#tab1')
      .doesNotExist(
        'the out-of-scope tab outlet unmounts its pages (React: handleOutOfScopeOutlet)',
      );
    assert.deepEqual(
      log,
      ['tab1:ionViewWillLeave'],
      'the tab page leaves with its parent',
    );

    log.length = 0;
    await click('#other-back');
    await settled();
    assert.strictEqual(currentURL(), '/tabs/tab1');
    assert.deepEqual(rootPageNames(visiblePages('#root')), ['tabs-page']);
    assert.deepEqual(
      visiblePages('#tabs-outlet').map((p) => p.id),
      ['tab1'],
    );
    assert.deepEqual(log, ['tab1:ionViewWillEnter'], 'and enters with it');
  });
});

/** Port of `react-router/test/base/tests/e2e/specs/tabs.cy.js` and `playwright/tabs.spec.ts`. */
module('tabs | Tabs', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, tabs, routing);
  });

  // Verifies fix for https://github.com/ionic-team/ionic-framework/issues/23101
  test('should return to previous tab instance when using the ion-back-button', async function () {
    await visit('/tabs/tab1');

    await click('#tabs-secondary');
    assertIonPageVisible('tab1-secondary');

    await click('ion-tab-button#tab-button-tab2-secondary');
    assertIonPageHidden('tab1-secondary');
    assertIonPageVisible('tab2-secondary');

    await click('ion-tab-button#tab-button-tab1-secondary');
    assertIonPageHidden('tab2-secondary');
    assertIonPageVisible('tab1-secondary');

    await ionBackClick('tab1-secondary');
    assertIonPageDoesNotExist('tabs-secondary');
    assertIonPageVisible('tab1');
  });

  test('should hide /tabs views when navigating to /tabs-secondary (segment-aware scope)', async function () {
    await visit('/tabs/tab1');
    assertIonPageVisible('tab1');

    await click('#tabs-secondary');
    assertIonPageVisible('tab1-secondary');
    assertIonPageDoesNotExist('tab1');
  });

  // Verifies fix for https://github.com/ionic-team/ionic-framework/issues/25141
  test('browser back from preserved child page should sync URL and display', async function (assert) {
    await visit('/tabs/tab1');
    assertIonPageVisible('tab1');

    await click('#child-one');
    assertIonPageHidden('tab1');
    assertIonPageVisible('tab1child1');

    await ionTabClick('Tab2');
    assertIonPageHidden('tab1child1');
    assertIonPageVisible('tab2');

    await ionTabClick('Tab1');
    assertIonPageHidden('tab2');
    assertIonPageVisible('tab1child1');

    await browserBack();
    assert.true(currentURL().includes('/tabs/tab1'));
    assertIonPageHidden('tab1child1');
    assertIonPageVisible('tab1');
    assert.dom('ion-tab-button.tab-selected').containsText('Tab1');
  });

  test('should show home page after cross-tab nav then immediate tab click', async function () {
    await visit('/routing/tabs/home');
    assertIonPageVisible('home-page');

    await ionNav('ion-item', 'Details 1 on settings');
    await ionTabClick('Home');
    assertIonPageVisible('home-page');
  });

  test('back button defaultHref should work on direct deep-link load of tab child page', async function (assert) {
    await visit('/tabs/tab1/child');
    assertIonPageVisible('tab1child1');

    await ionBackClick('tab1child1');
    assertIonPageVisible('tab1');
    assert.strictEqual(currentURL(), '/tabs/tab1');
  });

  // Verifies fix for https://github.com/ionic-team/ionic-framework/issues/23087
  test('should return to correct view and url when going back from child page after switching tabs', async function (assert) {
    await visit('/tabs/tab1');

    await click('#child-one');
    assertIonPageHidden('tab1');
    assertIonPageVisible('tab1child1');

    await click('ion-tab-button#tab-button-tab2');
    assertIonPageHidden('tab1child1');
    assertIonPageVisible('tab2');

    await click('ion-tab-button#tab-button-tab1');
    assertIonPageHidden('tab2');
    assertIonPageVisible('tab1child1');

    await ionBackClick('tab1child1');
    assertIonPageHidden('tab1child1');
    assertIonPageVisible('tab1');

    assert.true(currentURL().includes('/tabs/tab1'));
  });
});
