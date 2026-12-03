import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { hash } from '@ember/helper';
import type { TOC } from '@ember/component/template-only';
import { on } from '@ember/modifier';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import { modifier } from 'ember-modifier';
import IonNav from '#src/components/ion-nav.gts';
import IonBackButton from '#src/components/ion-back-button.gts';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import {
  IonButtons,
  IonContent,
  IonHeader,
  IonLabel,
  IonNavLink,
  IonTitle,
  IonToolbar,
} from '#src/components/generated/index.ts';

interface NavRef {
  current: HTMLIonNavElement | null;
}

const setNavRef = modifier((el: HTMLIonNavElement, [ref]: [NavRef]) => {
  ref.current = el;
});

/** Waits until the nav finished its transitions and `selector` is in the nav. */
async function navShows(selector: string): Promise<void> {
  await waitUntil(() => document.querySelector(`ion-nav ${selector}`), {
    timeout: 5000,
  });
  const nav = document.querySelector('ion-nav')!;
  await waitUntil(
    () => nav.querySelectorAll('.ion-page-invisible').length === 0,
    { timeout: 5000 },
  );
  await settled();
}

class PageThree extends Component<{ Args: { nav: NavRef } }> {
  constructor(owner: Owner, args: { nav: NavRef }) {
    super(owner, args);
    registerDestructor(this, () =>
      window.dispatchEvent(new CustomEvent('pageThreeUnmounted')),
    );
  }

  popToRoot = () => void this.args.nav.current!.popToRoot();

  <template>
    <IonHeader>
      <IonToolbar>
        <IonTitle>Page Three</IonTitle>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
      </IonToolbar>
    </IonHeader>
    <IonContent id="pageThreeContent">
      <IonLabel>Page three content</IonLabel>
      <IonButton {{on "click" this.popToRoot}}>popToRoot</IonButton>
    </IonContent>
  </template>
}

class PageTwo extends Component<{ Args: { someValue: string; nav: NavRef } }> {
  get json() {
    return JSON.stringify({ someValue: this.args.someValue });
  }

  <template>
    <IonHeader>
      <IonToolbar>
        <IonTitle>Page Two</IonTitle>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
      </IonToolbar>
    </IonHeader>
    <IonContent id="pageTwoContent">
      <IonLabel>Page two content</IonLabel>
      <div id="pageTwoProps">{{this.json}}</div>
      <IonNavLink
        @routerDirection="forward"
        @component={{PageThree}}
        @componentProps={{hash nav=@nav}}
      >
        <IonButton>Go to Page Three</IonButton>
      </IonNavLink>
    </IonContent>
  </template>
}

class PageOne extends Component<{
  Args: {
    someString: string;
    someNumber: number;
    someBoolean: boolean;
    nav: NavRef;
  };
}> {
  get json() {
    const { someString, someNumber, someBoolean } = this.args;
    return JSON.stringify({ someString, someNumber, someBoolean });
  }

  get navDefined() {
    return this.args.nav.current !== null ? 'true' : 'false';
  }

  <template>
    <IonHeader>
      <IonToolbar>
        <IonTitle>Page One</IonTitle>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
      </IonToolbar>
    </IonHeader>
    <IonContent id="pageOneContent">
      <IonLabel>Page one content</IonLabel>
      <div id="pageOneProps">{{this.json}}</div>
      <div id="navRef">Nav ref is defined: {{this.navDefined}}</div>
      <IonNavLink
        @routerDirection="forward"
        @component={{PageTwo}}
        @componentProps={{hash someValue="Hello" nav=@nav}}
      >
        <IonButton>Go to Page Two</IonButton>
      </IonNavLink>
    </IonContent>
  </template>
}

async function renderNav(): Promise<NavRef> {
  const ref: NavRef = { current: null };
  await render(
    <template>
      <IonPage>
        <IonNav
          @root={{PageOne}}
          @rootParams={{hash
            someString="Hello"
            someNumber=3
            someBoolean=true
            nav=ref
          }}
          {{setNavRef ref}}
        />
      </IonPage>
    </template>,
  );
  await navShows('#pageOneContent');
  return ref;
}

function buttonWithText(text: string): HTMLElement {
  const button = Array.from(
    document.querySelectorAll<HTMLElement>('ion-nav ion-button'),
  ).find((b) => b.textContent?.trim() === text);
  if (!button) throw new Error(`no ion-button "${text}"`);
  return button;
}

module('ion-nav | IonNav', function (hooks) {
  setupRenderingTest(hooks);

  test('should render the root page', async function (this: RenderingTestContext, assert) {
    await renderNav();
    assert.dom('ion-nav').containsText('Page one content');
  });

  test('should have a ref defined', async function (this: RenderingTestContext, assert) {
    const ref = await renderNav();
    assert.dom('#navRef').hasText('Nav ref is defined: true');
    assert.strictEqual(ref.current?.tagName, 'ION-NAV');
  });

  test('should push a page', async function (this: RenderingTestContext, assert) {
    await renderNav();
    await click(buttonWithText('Go to Page Two'));
    await navShows('#pageTwoContent');
    assert.dom('#pageTwoContent').isVisible();
    assert.dom('ion-nav').containsText('Page two content');
    assert.dom('ion-nav .ion-page').exists({ count: 2 });
  });

  test('should pop a page', async function (this: RenderingTestContext, assert) {
    await renderNav();
    await click(buttonWithText('Go to Page Two'));
    await navShows('#pageTwoContent');
    assert.dom('#pageTwoContent').isVisible();
    assert.dom('ion-nav').containsText('Page two content');
    assert.dom('ion-nav .ion-page').exists({ count: 2 });

    await click('.ion-page.can-go-back ion-back-button');
    await waitUntil(
      () => document.querySelectorAll('ion-nav .ion-page').length === 1,
      { timeout: 5000 },
    );
    await navShows('#pageOneContent');

    assert.dom('#pageOneContent').isVisible();
    assert.dom('ion-nav').containsText('Page one content');
    assert.dom('ion-nav .ion-page').exists({ count: 1 });
  });

  test('should pass params to the page', async function (this: RenderingTestContext, assert) {
    await renderNav();
    assert
      .dom('#pageOneProps')
      .hasText('{"someString":"Hello","someNumber":3,"someBoolean":true}');
  });

  test('should pass componentProps to sub pages', async function (this: RenderingTestContext, assert) {
    await renderNav();
    await click(buttonWithText('Go to Page Two'));
    await navShows('#pageTwoContent');
    assert.dom('#pageTwoContent').isVisible();
    assert.dom('#pageTwoProps').hasText('{"someValue":"Hello"}');
  });

  test('should unmount pages when popping to root', async function (this: RenderingTestContext, assert) {
    await renderNav();
    await click(buttonWithText('Go to Page Two'));
    await navShows('#pageTwoContent');
    await click(buttonWithText('Go to Page Three'));
    await navShows('#pageThreeContent');
    assert.dom('#pageThreeContent').isVisible();

    let unmounted = 0;
    const listener = () => unmounted++;
    window.addEventListener('pageThreeUnmounted', listener);
    try {
      await click(buttonWithText('popToRoot'));
      await waitUntil(() => !document.querySelector('#pageThreeContent'), {
        timeout: 5000,
      });
      await settled();
      assert.dom('#pageThreeContent').doesNotExist();
      assert.strictEqual(unmounted, 1);
    } finally {
      window.removeEventListener('pageThreeUnmounted', listener);
    }
  });
});

class NavChild extends Component<{ Args: { title?: string } }> {
  get title() {
    return this.args.title ?? 'Default Title';
  }

  <template>
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Nav - Child</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent
      class="ion-padding"
      id="nav-child-content"
    >{{this.title}}</IonContent>
  </template>
}

class NavRoot extends Component<{ Args: { message: string } }> {
  pushPage = () => {
    const ionNav = document.querySelector('ion-nav')!;
    void ionNav.push(NavChild, { title: 'Custom Title' });
  };

  <template>
    <IonContent class="ion-padding">
      <div id="nav-root-params">Message: {{@message}}</div>
      <IonButton
        @expand="block"
        id="push-nav-child"
        {{on "click" this.pushPage}}
      >Go to Nav Child</IonButton>
    </IonContent>
  </template>
}

/** Vue renders the nav inside a modal from `modalController`; here it is rendered in place. */
module('vue | navigation', function (hooks) {
  setupRenderingTest(hooks);

  test('should push a page with props', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <IonNav @root={{NavRoot}} @rootParams={{hash message="Hello World!"}} />
      </template>,
    );
    await navShows('#nav-root-params');
    await click('#push-nav-child');
    await navShows('#nav-child-content');
    assert.dom('#nav-child-content').hasText('Custom Title');
  });

  test('nav should support kebab-case root-params', async function (this: RenderingTestContext, assert) {
    // Ember has no kebab-case args; the case is `@rootParams` reaching the root page.
    await render(
      <template>
        <IonNav @root={{NavRoot}} @rootParams={{hash message="Hello World!"}} />
      </template>,
    );
    await navShows('#nav-root-params');
    assert.dom('#nav-root-params').hasText('Message: Hello World!');
  });
});

class Counter {
  @tracked title = 'one';
}

const ReactivePage: TOC<{ Args: { title: string } }> = <template>
  <p id="reactive-title">{{@title}}</p>
</template>;

class DestroyLog {
  destroyed = 0;
}

class LoggedPage extends Component<{ Args: { log: DestroyLog } }> {
  constructor(owner: Owner, args: { log: DestroyLog }) {
    super(owner, args);
    registerDestructor(this, () => args.log.destroyed++);
  }

  <template>
    <p id="logged">logged</p>
  </template>
}

class Toggle {
  @tracked show = true;
}

module('Integration | IonNav (Ember)', function (hooks) {
  setupRenderingTest(hooks);

  test('getter params stay reactive in a pushed Glimmer page', async function (this: RenderingTestContext, assert) {
    const state = new Counter();
    const ref: NavRef = { current: null };
    await render(<template><IonNav {{setNavRef ref}} /></template>);
    await waitUntil(() => ref.current?.classList.contains('hydrated'), {
      timeout: 5000,
    });
    await ref.current!.push(ReactivePage, {
      get title() {
        return state.title;
      },
    });
    await navShows('#reactive-title');
    assert.dom('#reactive-title').hasText('one');
    state.title = 'two';
    await settled();
    assert.dom('#reactive-title').hasText('two');
  });

  test('the view host gets ion-page and the page renders inside it', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <IonNav @root={{ReactivePage}} @rootParams={{hash title="x"}} />
      </template>,
    );
    await navShows('#reactive-title');
    const host = document.querySelector('#reactive-title')!.parentElement!;
    assert.strictEqual(host.parentElement?.tagName, 'ION-NAV');
    assert.true(host.classList.contains('ion-page'));
  });

  test('destroying IonNav destroys its pages', async function (this: RenderingTestContext, assert) {
    const log = new DestroyLog();
    const toggle = new Toggle();
    await render(
      <template>
        {{#if toggle.show}}<IonNav
            @root={{LoggedPage}}
            @rootParams={{hash log=log}}
          />{{/if}}
      </template>,
    );
    await navShows('#logged');
    toggle.show = false;
    await settled();
    assert.dom('#logged').doesNotExist();
    assert.strictEqual(log.destroyed, 1);
  });

  test('a tag name page falls back to core behavior', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <IonNav @root="ion-label" @rootParams={{hash color="primary"}} />
      </template>,
    );
    await waitUntil(() => document.querySelector('ion-nav > ion-label'), {
      timeout: 5000,
    });
    const el = document.querySelector(
      'ion-nav > ion-label',
    ) as HTMLIonLabelElement;
    assert.true(el.classList.contains('ion-page'));
    assert.strictEqual(el.color, 'primary');
  });
});
