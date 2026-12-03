/**
 * Page groups of `react-router/test/base/src/pages` used by the Playwright specs (`tests/e2e/playwright`):
 * disabled-button, index-sibling (and empty-path-sibling), navigate-root, outlet-unmount-before-ready,
 * router-link-modifier-click, splat-sibling, stale-register, tab-lifecycle.
 */
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { schedule } from '@ember/runloop';
import { modifier } from 'ember-modifier';
import type { TOC } from '@ember/component/template-only';
import {
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonButton,
  IonBackButton,
  IonLabel,
  IonList,
  IonItem,
  IonTabs,
  IonTabBar,
  IonTabButton,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import type IonRouterService from '#src/services/ion-router.ts';
import { ParamsRoute, redirectTo } from '../routes.ts';
import type { Feature } from './index.gts';

const Header: TOC<{
  Args: { title: string; back?: boolean; defaultHref?: string };
}> = <template>
  <IonHeader>
    <IonToolbar>
      {{#if @back}}
        <IonButtons slot="start"><IonBackButton
            @defaultHref={{@defaultHref}}
          /></IonButtons>
      {{/if}}
      <IonTitle>{{@title}}</IonTitle>
    </IonToolbar>
  </IonHeader>
</template>;

/** `useState(0)` with an increment button. */
class Counter {
  @tracked count = 0;
  increment = (): void => {
    this.count++;
  };
}

// ---------------------------------------------------------------------------------------------------------------
// disabled-button
// ---------------------------------------------------------------------------------------------------------------

class DisabledButton extends Component {
  @tracked toggleDisabled = false;
  toggle = (): void => {
    this.toggleDisabled = !this.toggleDisabled;
  };

  <template>
    <IonPage data-pageid="disabled-button">
      <Header @title="Disabled Button" />
      <IonContent>
        <IonButton id="btn-false" @disabled={{false}}>disabled false</IonButton>
        <IonButton id="btn-true" @disabled={{true}}>disabled true</IonButton>
        <IonButton id="btn-aria" aria-expanded="false">aria-expanded false</IonButton>
        <IonButton id="btn-toggle" @disabled={{this.toggleDisabled}}>toggle
          target</IonButton>
        <IonButton
          id="btn-do-toggle"
          {{on "click" this.toggle}}
        >toggle</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

export const disabledButton: Feature = {
  map() {
    this.route('disabled-button');
  },
  registrations: {
    'template:disabled-button': <template><DisabledButton /></template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// index-sibling, empty-path-sibling
// ---------------------------------------------------------------------------------------------------------------

class SiblingHome extends Component<{
  Args: { pageId: string; detailHref: string };
}> {
  counter = new Counter();

  <template>
    <IonPage data-pageid={{@pageId}}>
      <Header @title="Home" />
      <IonContent>
        <IonButton
          data-testid="increment"
          {{on "click" this.counter.increment}}
        >Increment</IonButton>
        <div data-testid="count">{{this.counter.count}}</div>
        <IonList>
          <IonItem
            @detail={{true}}
            @routerLink={{@detailHref}}
            data-testid="open-detail"
          ><IonLabel>Open item 12</IonLabel></IonItem>
        </IonList>
      </IonContent>
    </IonPage>
  </template>
}

const SiblingDetail: TOC<{
  Args: { pageId: string; backHref: string; model: { id: string } };
}> = <template>
  <IonPage data-pageid={{@pageId}}>
    <Header @title="Detail" @back={{true}} @defaultHref={{@backHref}} />
    <IonContent>
      <div data-testid="detail-id">{{@model.id}}</div>
    </IonContent>
  </IonPage>
</template>;

/** The page that is the outlet's home: an index route here, an empty-path route in `emptyPathSibling`. */
const OutletPage = <template><IonRouterOutlet @ionPage={{true}} /></template>;

const IndexSiblingDetail: TOC<{ Args: { model: { id: string } } }> = <template>
  <SiblingDetail
    @pageId="index-sibling-detail"
    @backHref="/index-sibling"
    @model={{@model}}
  />
</template>;

export const indexSibling: Feature = {
  map() {
    this.route('index-sibling', function () {
      this.route('detail', { path: 'detail/:id' });
    });
  },
  registrations: {
    'template:index-sibling': OutletPage,
    'template:index-sibling/index': <template>
      <SiblingHome
        @pageId="index-sibling-home"
        @detailHref="/index-sibling/detail/12"
      />
    </template>,
    'route:index-sibling.detail': ParamsRoute,
    'template:index-sibling/detail': IndexSiblingDetail,
  },
};

const EmptyPathSiblingDetail: TOC<{ Args: { model: { id: string } } }> =
  <template>
    <SiblingDetail
      @pageId="empty-path-sibling-detail"
      @backHref="/empty-path-sibling"
      @model={{@model}}
    />
  </template>;

export const emptyPathSibling: Feature = {
  map() {
    this.route('empty-path-sibling', function () {
      this.route('home', { path: '' });
      this.route('detail', { path: 'detail/:id' });
    });
  },
  registrations: {
    'template:empty-path-sibling': OutletPage,
    'template:empty-path-sibling/home': <template>
      <SiblingHome
        @pageId="empty-path-sibling-home"
        @detailHref="/empty-path-sibling/detail/12"
      />
    </template>,
    'route:empty-path-sibling.detail': ParamsRoute,
    'template:empty-path-sibling/detail': EmptyPathSiblingDetail,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// navigate-root (flat routes in the root outlet)
// ---------------------------------------------------------------------------------------------------------------

class NavigateRootPageA extends Component {
  @service('ion-router') declare ionRouter: IonRouterService;

  get canGoBack(): string {
    // Read like a render-time `ionRouter.canGoBack()`: re-evaluated when the route info changes.
    void this.ionRouter.routeInfo;
    return this.ionRouter.canGoBack() ? 'yes' : 'no';
  }

  <template>
    <IonPage data-pageid="navigate-root-page-a">
      <Header @title="Page A" @back={{true}} />
      <IonContent>
        <p id="page-a-can-go-back">{{this.canGoBack}}</p>
        <IonButton id="go-to-page-b" @routerLink="/navigate-root/page-b">Go to
          Page B</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

const NavigateRootPageB = <template>
  <IonPage data-pageid="navigate-root-page-b">
    <Header @title="Page B" @back={{true}} />
    <IonContent>
      <IonButton id="go-to-page-c" @routerLink="/navigate-root/page-c">Go to
        Page C</IonButton>
    </IonContent>
  </IonPage>
</template>;

class NavigateRootPageC extends Component {
  @service('ion-router') declare ionRouter: IonRouterService;

  get canGoBack(): string {
    void this.ionRouter.routeInfo;
    return this.ionRouter.canGoBack() ? 'yes' : 'no';
  }

  navigateRoot = (): void => {
    this.ionRouter.navigateRoot('/navigate-root/page-a');
  };

  <template>
    <IonPage data-pageid="navigate-root-page-c">
      <Header @title="Page C" @back={{true}} />
      <IonContent>
        <p id="page-c-can-go-back">{{this.canGoBack}}</p>
        <IonButton
          id="navigate-root-to-page-a"
          {{on "click" this.navigateRoot}}
        >Navigate Root to Page A</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

export const navigateRoot: Feature = {
  map() {
    this.route('navigate-root', function () {
      this.route('page-a');
      this.route('page-b');
      this.route('page-c');
    });
  },
  registrations: {
    'template:navigate-root/page-a': <template><NavigateRootPageA /></template>,
    'template:navigate-root/page-b': NavigateRootPageB,
    'template:navigate-root/page-c': <template><NavigateRootPageC /></template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// outlet-unmount-before-ready
// ---------------------------------------------------------------------------------------------------------------

class OutletUnmountBeforeReady extends Component {
  @tracked mounted = false;
  @tracked attempts = 0;

  mount = (): void => {
    this.attempts++;
    this.mounted = true;
  };

  /**
   * React's `useLayoutEffect(onMounted)`: unmount the outlet as soon as it is in the DOM. The `actions` queue runs
   * before `afterRender`, where the outlet would connect.
   */
  unmountOnInsert = modifier(() => {
    schedule('actions', () => {
      this.mounted = false;
    });
  });

  <template>
    <IonPage data-pageid="outlet-unmount-before-ready">
      <Header @title="Outlet Unmount Before Ready" />
      <IonContent>
        <IonButton id="mount-transient-outlet" {{on "click" this.mount}}>Mount
          and unmount outlet</IonButton>
        <p id="attempts">{{this.attempts}}</p>
        {{#if this.mounted}}
          <IonRouterOutlet @ionPage={{true}} {{this.unmountOnInsert}} />
        {{/if}}
      </IonContent>
    </IonPage>
  </template>
}

export const outletUnmountBeforeReady: Feature = {
  map() {
    // The transient outlet's `<Route path="*">`: the index child it renders.
    this.route('outlet-unmount-before-ready', function () {});
  },
  registrations: {
    'template:outlet-unmount-before-ready': <template>
      <OutletUnmountBeforeReady />
    </template>,
    'template:outlet-unmount-before-ready/index': <template>
      <IonPage>Transient page</IonPage>
    </template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// router-link-modifier-click
// ---------------------------------------------------------------------------------------------------------------

export const routerLinkModifierClick: Feature = {
  map() {
    this.route('router-link-modifier-click', function () {
      this.route('target');
    });
  },
  registrations: {
    'template:router-link-modifier-click/index': <template>
      <IonPage data-pageid="router-link-modifier-click">
        <Header @title="Router Link Modifier Click" />
        <IonContent>
          <IonItem
            id="nav-to-target"
            @routerLink="/router-link-modifier-click/target"
          ><IonLabel>Navigate to Target</IonLabel></IonItem>
        </IonContent>
      </IonPage>
    </template>,
    'template:router-link-modifier-click/target': <template>
      <IonPage data-pageid="router-link-modifier-click-target">
        <Header
          @title="Target Page"
          @back={{true}}
          @defaultHref="/router-link-modifier-click"
        />
        <IonContent><p>Target Page</p></IonContent>
      </IonPage>
    </template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// splat-sibling
// ---------------------------------------------------------------------------------------------------------------

class SplatHome extends Component {
  counter = new Counter();

  <template>
    <IonPage data-pageid="splat-sibling-home">
      <Header @title="Splat Home" />
      <IonContent>
        <IonButton
          data-testid="increment"
          {{on "click" this.counter.increment}}
        >Increment</IonButton>
        <div data-testid="count">{{this.counter.count}}</div>
        <IonList>
          <IonItem
            @detail={{true}}
            @routerLink="/splat-sibling/detail/12"
            data-testid="open-detail"
          ><IonLabel>Open item 12</IonLabel></IonItem>
        </IonList>
      </IonContent>
    </IonPage>
  </template>
}

const SplatSiblingDetail: TOC<{ Args: { model: { id: string } } }> = <template>
  <IonPage data-pageid="splat-sibling-detail">
    <Header @title="Detail" @back={{true}} @defaultHref="/splat-sibling" />
    <IonContent>
      <div data-testid="detail-id">{{@model.id}}</div>
    </IonContent>
  </IonPage>
</template>;

export const splatSibling: Feature = {
  map() {
    this.route('splat-sibling', function () {
      this.route('detail', { path: 'detail/:id' });
      // React's `path="*"` also matches the outlet's own path; Ember's `*path` needs a segment, so the index
      // route renders the same page.
      this.route('splat', { path: '*path' });
    });
  },
  registrations: {
    'template:splat-sibling': <template>
      <IonRouterOutlet @ionPage={{true}} id="splat-sibling-outlet" />
    </template>,
    'template:splat-sibling/index': <template><SplatHome /></template>,
    'template:splat-sibling/splat': <template><SplatHome /></template>,
    'route:splat-sibling.detail': ParamsRoute,
    'template:splat-sibling/detail': SplatSiblingDetail,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// stale-register, stale-register-no-catch-all
// ---------------------------------------------------------------------------------------------------------------

/** React's `AuthContext`: one per `StaleRegister` mount. Keyed by base, held by the outer page. */
class Auth {
  @tracked loggedIn = false;
}
const AUTH = new WeakMap<object, Map<string, Auth>>();
function authFor(owner: object, base: string): Auth {
  let byBase = AUTH.get(owner);
  if (!byBase) AUTH.set(owner, (byBase = new Map()));
  let auth = byBase.get(base);
  if (!auth) byBase.set(base, (auth = new Auth()));
  return auth;
}

class StaleRegisterJoin extends Component<{ Args: { base: string } }> {
  @service('ion-router') declare ionRouter: IonRouterService;

  get auth(): Auth {
    return authFor(this.ionRouter, this.args.base);
  }

  logIn = (): void => {
    this.auth.loggedIn = true;
    this.ionRouter.push(`${this.args.base}/verify`, 'forward');
  };

  <template>
    {{! GuardAnonOnly }}
    {{#unless this.auth.loggedIn}}
      <IonPage data-pageid="stale-register-join">
        <Header @title="Join" />
        <IonContent>
          <IonButton data-testid="log-in" {{on "click" this.logIn}}>Log in</IonButton>
        </IonContent>
      </IonPage>
    {{/unless}}
  </template>
}

class StaleRegisterVerify extends Component<{ Args: { base: string } }> {
  @service('ion-router') declare ionRouter: IonRouterService;

  logOut = (): void => {
    authFor(this.ionRouter, this.args.base).loggedIn = false;
    this.ionRouter.navigateRoot(`${this.args.base}/join`);
  };

  <template>
    <IonPage data-pageid="stale-register-verify">
      <Header @title="Verify" />
      <IonContent>
        <IonButton data-testid="log-out" {{on "click" this.logOut}}>Log out</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

const StaleRegisterNotFound = <template>
  <IonPage data-pageid="stale-register-not-found">
    <IonContent>Not found</IonContent>
  </IonPage>
</template>;

/**
 * `<Route path="*">` holding the inner outlet: in Ember the shell is a pathless (`path: ''`) parent of `join`, and,
 * with a catch-all, of a `*path` route.
 */
function staleRegister(base: string, catchAll: boolean): Feature {
  const name = base.slice(1);
  return {
    map() {
      this.route(name, function () {
        this.route('verify');
        this.route('shell', { path: '' }, function () {
          this.route('join', function () {
            this.route('rest', { path: '*rest' });
          });
          if (catchAll) this.route('not-found', { path: '*path' });
        });
      });
    },
    registrations: {
      [`template:${name}`]: <template>
        <IonRouterOutlet @ionPage={{true}} id="stale-register-outer" />
      </template>,
      [`template:${name}/verify`]: <template>
        <StaleRegisterVerify @base={{base}} />
      </template>,
      [`template:${name}/shell`]: <template>
        <IonPage data-pageid="stale-register-shell">
          <IonRouterOutlet id="stale-register-inner" />
        </IonPage>
      </template>,
      // `join/*`: the join page at `join` and below it.
      [`template:${name}/shell/join/index`]: <template>
        <StaleRegisterJoin @base={{base}} />
      </template>,
      [`template:${name}/shell/join/rest`]: <template>
        <StaleRegisterJoin @base={{base}} />
      </template>,
      ...(catchAll
        ? { [`template:${name}/shell/not-found`]: StaleRegisterNotFound }
        : {}),
    },
  };
}

export const staleRegisterCatchAll = staleRegister('/stale-register', true);
export const staleRegisterNoCatchAll = staleRegister(
  '/stale-register-no-catch-all',
  false,
);

// ---------------------------------------------------------------------------------------------------------------
// tab-lifecycle, tab-lifecycle-outside
// ---------------------------------------------------------------------------------------------------------------

const TabLifecycle = <template>
  <IonTabs data-pageid="tab-lifecycle">
    <IonRouterOutlet id="tab-lifecycle" />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="home" @href="/tab-lifecycle/home"><IonLabel
        >Home</IonLabel></IonTabButton>
      <IonTabButton @tab="settings" @href="/tab-lifecycle/settings"><IonLabel
        >Settings</IonLabel></IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>;

export const tabLifecycle: Feature = {
  map() {
    this.route('tab-lifecycle', function () {
      this.route('home');
      this.route('settings');
    });
    this.route('tab-lifecycle-outside');
  },
  registrations: {
    'template:tab-lifecycle': TabLifecycle,
    'route:tab-lifecycle.index': redirectTo('tab-lifecycle.home'),
    'template:tab-lifecycle/home': <template>
      <IonPage data-pageid="tab-lifecycle-home">
        <Header @title="Home Tab" />
        <IonContent>
          <IonButton @routerLink="/tab-lifecycle-outside" id="go-outside">Go
            Outside Tabs</IonButton>
        </IonContent>
      </IonPage>
    </template>,
    'template:tab-lifecycle/settings': <template>
      <IonPage data-pageid="tab-lifecycle-settings">
        <Header @title="Settings Tab" />
        <IonContent>
          <IonButton
            @routerLink="/tab-lifecycle-outside"
            id="go-outside-settings"
          >Go Outside Tabs</IonButton>
        </IonContent>
      </IonPage>
    </template>,
    'template:tab-lifecycle-outside': <template>
      <IonPage data-pageid="tab-lifecycle-outside">
        <Header
          @title="Outside Tabs"
          @back={{true}}
          @defaultHref="/tab-lifecycle/home"
        />
        <IonContent>
          <IonButton @routerLink="/tab-lifecycle/home" id="go-back-to-tabs">Back
            to Tabs</IonButton>
        </IonContent>
      </IonPage>
    </template>,
  },
};
