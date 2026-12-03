import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  render,
  settled,
  setupOnerror,
  resetOnerror,
  waitUntil,
} from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { getOwner } from '@ember/owner';
import IonTabs, {
  type IonTabsContextState,
} from '#src/components/ion-tabs.gts';
import IonTabBar from '#src/components/ion-tab-bar.gts';
import IonTabButton from '#src/components/ion-tab-button.gts';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import IonPage from '#src/components/ion-page.gts';
import { IonLabel, IonTab } from '#src/components/generated/index.ts';
import { defaultNavContext, setNavContext } from '#src/nav/nav-context.ts';
import type { RouteInfo } from '#src/nav/types.ts';

class TabSwitcher extends Component<{ Args: { tabs: IonTabsContextState } }> {
  @tracked selectResult = '';

  selectTab2 = () =>
    (this.selectResult = String(this.args.tabs.selectTab('tab2')));
  selectMissing = () =>
    (this.selectResult = String(this.args.tabs.selectTab('missing')));

  <template>
    <div>
      <button
        id="select-tab2"
        type="button"
        {{on "click" this.selectTab2}}
      >Select Tab 2</button>
      <button
        id="select-missing-tab"
        type="button"
        {{on "click" this.selectMissing}}
      >Select Missing Tab</button>
      <p>selectTab result:
        <span id="select-result">{{this.selectResult}}</span></p>
      <p>activeTab: <span id="active-tab">{{@tabs.activeTab}}</span></p>
    </div>
  </template>
}

/** React's console.log calls in TabsBasic, recorded. */
class ConsoleLog {
  calls: [string, string][] = [];
  count(label: string, tab: string): number {
    return this.calls.filter(([l, t]) => l === label && t === tab).length;
  }
}

async function renderTabsBasic(log: ConsoleLog): Promise<void> {
  const onTabWillChange = (event: CustomEvent<{ tab: string }>) =>
    log.calls.push(['onIonTabsWillChange', event.detail.tab]);
  const onTabDidChange = (event: CustomEvent<{ tab: string }>) =>
    log.calls.push(['onIonTabsDidChange:', event.detail.tab]);
  await render(
    <template>
      <IonPage>
        <IonTabs
          @onIonTabsWillChange={{onTabWillChange}}
          @onIonTabsDidChange={{onTabDidChange}}
          as |tabs|
        >
          <div slot="top">
            <TabSwitcher @tabs={{tabs}} />
          </div>
          <IonTab @tab="tab1">
            <IonLabel>Tab 1 Content</IonLabel>
          </IonTab>
          <IonTab @tab="tab2">
            <IonLabel>Tab 2 Content</IonLabel>
          </IonTab>
          <IonTabBar slot="bottom">
            <IonTabButton @tab="tab1">
              <IonLabel>Tab 1</IonLabel>
            </IonTabButton>
            <IonTabButton @tab="tab2">
              <IonLabel>Tab 2</IonLabel>
            </IonTabButton>
          </IonTabBar>
        </IonTabs>
      </IonPage>
    </template>,
  );
  await tabsReady();
}

// `@tab` is a property (DESIGN §4.1), not an attribute, so buttons are found by the id core gives them.

/** Core selects the first tab once `ion-tabs` loaded. */
async function tabsReady(): Promise<void> {
  await waitUntil(() => document.querySelector('ion-tab-button.tab-selected'), {
    timeout: 5000,
  });
  await settled();
}

function tabEl(index: number): Element {
  return document.querySelectorAll('ion-tab')[index]!;
}

/** Tab switches are async in core (`select()`); wait for the tab bar to follow. */
async function selected(tab: string): Promise<void> {
  await waitUntil(
    () => document.querySelector(`#tab-button-${tab}.tab-selected`),
    { timeout: 5000 },
  );
  await settled();
}

module('ion-tabs | Without IonRouterOutlet', function (hooks) {
  setupRenderingTest(hooks);

  test('should show correct tab when clicking the tab button', async function (this: RenderingTestContext, assert) {
    // Skipped upstream (Cypress visibility of a shadow-hidden host); passes here.
    await renderTabsBasic(new ConsoleLog());
    assert.dom(tabEl(0)).isVisible();
    assert.dom(tabEl(1)).isNotVisible();

    await click('#tab-button-tab2');
    await selected('tab2');

    assert.dom(tabEl(0)).isNotVisible();
    assert.dom(tabEl(1)).isVisible();

    await click('#tab-button-tab1');
    await selected('tab1');

    assert.dom(tabEl(0)).isVisible();
    assert.dom(tabEl(1)).isNotVisible();
  });

  test('should not change the URL when clicking the tab button', async function (this: RenderingTestContext, assert) {
    const before = window.location.href;
    await renderTabsBasic(new ConsoleLog());
    assert.strictEqual(window.location.href, before);

    await click('#tab-button-tab2');
    await selected('tab2');

    assert.strictEqual(window.location.href, before);
  });

  test('should fire tab change events once on tab click', async function (this: RenderingTestContext, assert) {
    const log = new ConsoleLog();
    await renderTabsBasic(log);
    await click('#tab-button-tab2');
    await selected('tab2');

    assert.strictEqual(log.count('onIonTabsWillChange', 'tab2'), 1);
    assert.strictEqual(log.count('onIonTabsDidChange:', 'tab2'), 1);
  });

  test('should select a tab with selectTab from IonTabsContext', async function (this: RenderingTestContext, assert) {
    const log = new ConsoleLog();
    await renderTabsBasic(log);
    await click('#select-tab2');
    await selected('tab2');

    assert.dom('#select-result').hasText('true');
    assert.dom(tabEl(1)).doesNotHaveClass('tab-hidden');
    assert.dom(tabEl(0)).hasClass('tab-hidden');
    assert.dom('#tab-button-tab2').hasClass('tab-selected');
    assert.strictEqual(log.count('onIonTabsWillChange', 'tab2'), 1);
    assert.strictEqual(log.count('onIonTabsDidChange:', 'tab2'), 1);
  });

  test('should return false from selectTab for a tab that does not exist', async function (this: RenderingTestContext, assert) {
    await renderTabsBasic(new ConsoleLog());
    await click('#select-tab2');
    await selected('tab2');
    assert.dom('#select-result').hasText('true');
    assert.dom(tabEl(1)).doesNotHaveClass('tab-hidden');

    await click('#select-missing-tab');

    assert.dom('#select-result').hasText('false');
    assert.dom(tabEl(1)).doesNotHaveClass('tab-hidden');
    assert.dom('#tab-button-tab2').hasClass('tab-selected');
  });

  test('should update activeTab on IonTabsContext when the selected tab changes', async function (this: RenderingTestContext, assert) {
    await renderTabsBasic(new ConsoleLog());
    assert.dom('#active-tab').hasText('tab1');

    await click('#select-tab2');
    await selected('tab2');
    assert.dom('#active-tab').hasText('tab2');

    await click('#tab-button-tab1');
    await selected('tab1');
    assert.dom('#active-tab').hasText('tab1');
  });
});

module(
  'ion-tabs | Function Children Without IonRouterOutlet',
  function (hooks) {
    setupRenderingTest(hooks);

    test('should render the tabs returned by the function', async function (this: RenderingTestContext, assert) {
      // React's function child → the block form; the block may also use what it yields.
      await render(
        <template>
          <IonPage>
            <IonTabs as |tabs|>
              <IonTab @tab="tab1"><IonLabel>Tab 1 Content</IonLabel></IonTab>
              <IonTab @tab="tab2"><IonLabel>Tab 2 Content</IonLabel></IonTab>
              <IonTabBar slot="bottom">
                <IonTabButton @tab="tab1"><IonLabel>Tab 1</IonLabel></IonTabButton>
                <IonTabButton @tab="tab2"><IonLabel>Tab 2
                    {{if
                      tabs.hasRouterOutlet
                      "(routed)"
                    }}</IonLabel></IonTabButton>
              </IonTabBar>
            </IonTabs>
          </IonPage>
        </template>,
      );
      await tabsReady();
      assert.dom(tabEl(0)).doesNotHaveClass('tab-hidden');
      assert.dom('#tab-button-tab1').hasClass('tab-selected');

      await click('#tab-button-tab2');
      await selected('tab2');

      assert.dom(tabEl(1)).doesNotHaveClass('tab-hidden');
      assert.dom(tabEl(0)).hasClass('tab-hidden');
    });
  },
);

module('Integration | IonTabs (Ember)', function (hooks) {
  setupRenderingTest(hooks);

  hooks.afterEach(function () {
    resetOnerror();
  });

  test("throws React's error without an outlet or a tab", async function (assert) {
    const errors: string[] = [];
    setupOnerror((e: Error) => errors.push(e.message));
    await render(
      <template>
        <IonTabs><div>nothing</div></IonTabs>
      </template>,
    );
    assert.deepEqual(errors, [
      'IonTabs must contain an IonRouterOutlet or an IonTab',
    ]);
  });

  test("throws React's error with both an outlet and a tab", async function (assert) {
    const errors: string[] = [];
    setupOnerror((e: Error) => errors.push(e.message));
    await render(
      <template>
        <IonTabs><IonRouterOutlet /><IonTab @tab="a">a</IonTab></IonTabs>
      </template>,
    );
    assert.deepEqual(errors, [
      'IonTabs cannot contain an IonRouterOutlet and an IonTab at the same time',
    ]);
  });
});

class FakeRouter {
  @tracked routeInfo: RouteInfo = {
    id: '1',
    pathname: '/tabs/home',
    search: '',
  };
  calls: unknown[][] = [];
}

module(
  'Integration | IonTabs with an IonRouterOutlet (nav context)',
  function (hooks) {
    setupRenderingTest(hooks);

    test('the tab bar follows routeInfo and navigates through the nav context', async function (this: RenderingTestContext, assert) {
      const router = new FakeRouter();
      setNavContext(getOwner(this)!, {
        ...defaultNavContext,
        hasIonicRouter: () => true,
        get routeInfo() {
          return router.routeInfo;
        },
        setCurrentTab: (...args: unknown[]) =>
          router.calls.push(['setCurrentTab', ...args]),
        changeTab: (...args: unknown[]) =>
          router.calls.push(['changeTab', ...args]),
        resetTab: (...args: unknown[]) =>
          router.calls.push(['resetTab', ...args]),
      });
      const willChange: string[] = [];
      const onWill = (e: CustomEvent<{ tab: string }>) =>
        willChange.push(e.detail.tab);
      const clicked: string[] = [];
      const onClick = (e: CustomEvent<{ tab: string }>) =>
        clicked.push(e.detail.tab);

      await render(
        <template>
          <IonTabs @onIonTabsWillChange={{onWill}} as |tabs|>
            <IonRouterOutlet />
            <IonTabBar slot="bottom">
              <IonTabButton
                @tab="home"
                @href="/tabs/home"
                @onClick={{onClick}}
              >Home</IonTabButton>
              <IonTabButton @tab="home2" @href="/tabs/home2">Home 2</IonTabButton>
            </IonTabBar>
            <span id="active">{{tabs.activeTab}}</span>
            <span id="routed">{{tabs.hasRouterOutlet}}</span>
          </IonTabs>
        </template>,
      );
      await waitUntil(
        () => document.querySelector('ion-tab-button.tab-selected'),
        { timeout: 5000 },
      );
      await settled();

      assert.dom('ion-tabs').hasClass('hydrated');
      assert.true(
        document
          .querySelector('ion-tabs')!
          .parentElement!.classList.contains('ion-page'),
        'wrapped in an IonPage',
      );
      assert.dom('#routed').hasText('true');
      assert.dom('#active').hasText('home');
      assert.dom('#tab-button-home').hasClass('tab-selected');
      assert.deepEqual(router.calls[0], [
        'setCurrentTab',
        'home',
        router.routeInfo,
      ]);

      router.calls.length = 0;
      await click('#tab-button-home2');
      assert.deepEqual(
        willChange,
        ['home2'],
        'IonTabs handlers are called by the tab bar',
      );
      assert.deepEqual(router.calls, [
        ['changeTab', 'home2', '/tabs/home2', undefined],
      ]);

      // The router navigates: a similar prefix must select the right tab.
      router.routeInfo = { id: '2', pathname: '/tabs/home2', search: '' };
      await settled();
      await waitUntil(
        () => document.querySelector('#tab-button-home2.tab-selected'),
        { timeout: 5000 },
      );
      assert.dom('#tab-button-home').doesNotHaveClass('tab-selected');
      assert.dom('#active').hasText('home2');

      // A child page of home2, then home: home2 remembers where it was.
      router.routeInfo = { id: '3', pathname: '/tabs/home2/child', search: '' };
      await settled();
      router.routeInfo = { id: '4', pathname: '/tabs/home', search: '' };
      await settled();
      await waitUntil(
        () => document.querySelector('#tab-button-home.tab-selected'),
        { timeout: 5000 },
      );
      assert.strictEqual(
        (document.querySelector('#tab-button-home2') as HTMLIonTabButtonElement)
          .href,
        '/tabs/home2/child',
      );

      // Clicking the active tab on its root does nothing; on a child page it resets.
      router.calls.length = 0;
      await click('#tab-button-home');
      assert.deepEqual(clicked, ['home'], '@onClick receives the click');
      assert.deepEqual(router.calls, []);
      router.routeInfo = { id: '5', pathname: '/tabs/home/detail', search: '' };
      await settled();
      router.calls.length = 0;
      await click('#tab-button-home');
      assert.deepEqual(router.calls, [
        ['resetTab', 'home', '/tabs/home', undefined],
      ]);
    });
  },
);
