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
import { tracked } from '@glimmer/tracking';
import IonTabs from '#src/components/ion-tabs.gts';
import IonTabBar from '#src/components/ion-tab-bar.gts';
import IonTabButton from '#src/components/ion-tab-button.gts';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import IonPage from '#src/components/ion-page.gts';
import IonIcon from '#src/components/ion-icon.gts';
import {
  IonContent,
  IonFooter,
  IonLabel,
} from '#src/components/generated/index.ts';
import { ellipse, square, triangle } from 'ionicons/icons';

async function tabSelected(tab: string): Promise<void> {
  await waitUntil(
    () => document.querySelector(`#tab-button-${tab}.tab-selected`),
    { timeout: 5000 },
  );
  await settled();
}

module('vue | tab-bar', function (hooks) {
  setupRenderingTest(hooks);

  hooks.afterEach(() => resetOnerror());

  test('should not fail on non tab button elements', async function (this: RenderingTestContext, assert) {
    const errors: unknown[] = [];
    setupOnerror((e: unknown) => errors.push(e));
    await render(
      <template>
        <IonPage>
          <IonTabs>
            <IonRouterOutlet />
            {{! eslint-disable-next-line ember/template-no-html-comments }}
            <IonTabBar><!-- my comment --></IonTabBar>
          </IonTabs>
        </IonPage>
      </template>,
    );
    const tabBar = this.element.querySelector('ion-tab-bar')!;
    await waitUntil(() => tabBar.classList.contains('hydrated'), {
      timeout: 5000,
    });
    await settled();

    assert.deepEqual(errors, []);
    // 8 is a comment node.
    assert.strictEqual(tabBar.childNodes[0]?.nodeType, 8);
  });

  test('should set up tab state when used standalone, without ion-tabs', async function (this: RenderingTestContext, assert) {
    const errors: unknown[] = [];
    setupOnerror((e: unknown) => errors.push(e));
    await render(
      <template>
        <IonPage>
          <IonTabBar>
            <IonTabButton @tab="tab1">Tab 1</IonTabButton>
            <IonTabButton @tab="tab2">Tab 2</IonTabButton>
          </IonTabBar>
        </IonPage>
      </template>,
    );

    assert.deepEqual(errors, []);
    // With no router outlet the first tab is selected during setup.
    const tabBar = this.element.querySelector(
      'ion-tab-bar',
    ) as HTMLIonTabBarElement;
    assert.strictEqual(tabBar.selectedTab, 'tab1');
    assert.dom('ion-tab-button').exists({ count: 2 });
  });
});

class Standalone {
  @tracked activeTab = 'tab1';
  pushed: string[] = [];
}

/** Vue's TabsStandalone view: a tab bar with no ion-tabs or outlet; the app owns the active tab. */
async function renderStandalone(state: Standalone): Promise<void> {
  const tab1 = () => (state.activeTab = 'tab1');
  const tab2 = () => (state.activeTab = 'tab2');
  const routing = () => state.pushed.push('/routing');
  await render(
    <template>
      <IonPage data-pageid="tabs-standalone">
        <IonContent>
          <div id="active-tab">{{state.activeTab}}</div>
        </IonContent>
        <IonFooter>
          <IonTabBar>
            <IonTabButton @tab="tab1" @onClick={{tab1}}>
              <IonIcon @icon={{triangle}} />
              <IonLabel>Tab 1</IonLabel>
            </IonTabButton>
            <IonTabButton @tab="tab2" @onClick={{tab2}}>
              <IonIcon @icon={{ellipse}} />
              <IonLabel>Tab 2</IonLabel>
            </IonTabButton>
            <IonTabButton @tab="routing" @onClick={{routing}}>
              <IonIcon @icon={{square}} />
              <IonLabel>Routing</IonLabel>
            </IonTabButton>
          </IonTabBar>
        </IonFooter>
      </IonPage>
    </template>,
  );
  await tabSelected('tab1');
}

module('vue | tab-bar-standalone', function (hooks) {
  setupRenderingTest(hooks);

  hooks.afterEach(() => resetOnerror());

  test('should switch tabs on click without errors', async function (this: RenderingTestContext, assert) {
    const errors: unknown[] = [];
    setupOnerror((e: unknown) => errors.push(e));
    const url = window.location.href;
    const state = new Standalone();
    await renderStandalone(state);

    assert.dom('#tab-button-tab1').hasClass('tab-selected');
    assert.dom('#active-tab').hasText('tab1');

    await click('#tab-button-tab2');
    await tabSelected('tab2');

    assert.dom('#tab-button-tab2').hasClass('tab-selected');
    assert.dom('#tab-button-tab1').doesNotHaveClass('tab-selected');
    assert.dom('#active-tab').hasText('tab2');
    // With no router outlet, a tab button must not change the URL itself.
    assert.strictEqual(window.location.href, url);

    await click('#tab-button-tab1');
    await tabSelected('tab1');

    assert.dom('#tab-button-tab1').hasClass('tab-selected');
    assert.dom('#tab-button-tab2').doesNotHaveClass('tab-selected');
    assert.dom('#active-tab').hasText('tab1');

    assert.deepEqual(errors, []);
  });

  test('should navigate by method from a tab button', async function (this: RenderingTestContext, assert) {
    // Vue pushes to its router from @click; here the app's handler is called and nothing else navigates.
    const url = window.location.href;
    const state = new Standalone();
    await renderStandalone(state);

    await click('#tab-button-routing');

    assert.deepEqual(state.pushed, ['/routing']);
    assert.strictEqual(window.location.href, url);
  });
});

module('Integration | IonTabBar (Ember)', function (hooks) {
  setupRenderingTest(hooks);

  test('own change handlers fire on a standalone bar, and buttons added later are known', async function (this: RenderingTestContext, assert) {
    class S {
      @tracked showThird = false;
    }
    const s = new S();
    const will: string[] = [];
    const did: string[] = [];
    const onWill = (e: CustomEvent<{ tab: string }>) => will.push(e.detail.tab);
    const onDid = (e: CustomEvent<{ tab: string }>) => did.push(e.detail.tab);
    await render(
      <template>
        <IonTabBar
          @onIonTabsWillChange={{onWill}}
          @onIonTabsDidChange={{onDid}}
        >
          <IonTabButton @tab="a">A</IonTabButton>
          <IonTabButton @tab="b">B</IonTabButton>
          {{#if s.showThird}}<IonTabButton @tab="c">C</IonTabButton>{{/if}}
        </IonTabBar>
      </template>,
    );
    await tabSelected('a');
    await click('#tab-button-b');
    await tabSelected('b');
    assert.deepEqual(will, ['b']);
    assert.deepEqual(did, ['b']);

    s.showThird = true;
    await settled();
    await click('#tab-button-c');
    await tabSelected('c');
    assert.deepEqual(did, ['b', 'c']);
  });

  test('a tab button outside a tab bar calls @onClick with the tab', async function (this: RenderingTestContext, assert) {
    const got: unknown[] = [];
    const onClick = (e: CustomEvent<{ tab: string; href?: string }>) =>
      got.push([e.type, e.detail.tab, e.detail.href]);
    await render(
      <template>
        <IonTabButton
          @tab="solo"
          @href="/solo"
          @onClick={{onClick}}
        >Solo</IonTabButton>
      </template>,
    );
    await waitUntil(() => document.querySelector('ion-tab-button.hydrated'), {
      timeout: 5000,
    });
    await click('#tab-button-solo');
    assert.deepEqual(got, [['ionTabButtonClick', 'solo', '/solo']]);
  });
});
