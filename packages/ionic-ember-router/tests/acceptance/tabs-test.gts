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
      pages('#tabs-outlet').map((p) => p.id),
      ['tab1'],
    );
  });

  test('leaving the tabs keeps them alive; back shows the same tab', async function (assert) {
    await visit('/tabs/tab1');
    log.length = 0;
    await click('#to-other');
    assert.strictEqual(currentURL(), '/other');
    assert.deepEqual(rootPageNames(visiblePages('#root')), ['other']);
    assert
      .dom(document.querySelector('#tabs-page')?.parentElement)
      .hasClass('ion-page-hidden');
    assert.dom('#tab1').exists('the tab page stays mounted');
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
