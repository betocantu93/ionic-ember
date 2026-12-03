/**
 * Single-page groups of `react-router/test/base/src/pages`: search-params, tab-search-params, stale-view-cleanup,
 * dynamic-ionpage-classnames.
 */
import Component from '@glimmer/component';
import Controller from '@ember/controller';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import type RouterService from '@ember/routing/router-service';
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
import type { TOC } from '@ember/component/template-only';
import { ParamsRoute, redirectTo } from '../routes.ts';
import { NavigateButton } from './nav.gts';
import type { Feature } from './index.gts';

// ---------------------------------------------------------------------------------------------------------------
// search-params
// ---------------------------------------------------------------------------------------------------------------

/** `useSearchParams` for `q`: Ember declares query params on the controller. */
class SearchParamsController extends Controller {
  queryParams = ['q'];
  @tracked q = '';
}

class SearchParamsPage extends Component<{
  Args: { controller: SearchParamsController };
}> {
  @service('router') declare router: RouterService;

  /** `location.pathname + location.search`. */
  get currentPath(): string {
    return this.router.currentURL ?? '';
  }

  <template>
    <IonPage data-pageid="search-params">
      <IonHeader>
        <IonToolbar>
          <IonButtons slot="start"><IonBackButton /></IonButtons>
          <IonTitle>Search Params</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent>
        <div id="current-path">{{this.currentPath}}</div>
        <div id="query-value">{{@controller.q}}</div>
        <NavigateButton id="add-search" @to="/search-params?q=test">Add Search
          Param</NavigateButton>
        <NavigateButton id="change-search" @to="/search-params?q=changed">Change
          Search Param</NavigateButton>
        <NavigateButton id="remove-search" @to="/search-params">Remove Search
          Param</NavigateButton>
        <IonButton id="go-home" @routerLink="/">Go Home</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

const SearchParamsTemplate: TOC<{
  Args: { controller: SearchParamsController };
}> = <template><SearchParamsPage @controller={{@controller}} /></template>;

export const searchParams: Feature = {
  map() {
    this.route('search-params');
  },
  registrations: {
    'controller:search-params': SearchParamsController,
    'template:search-params': SearchParamsTemplate,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// tab-search-params
// ---------------------------------------------------------------------------------------------------------------

class Tab1Controller extends Controller {
  queryParams = ['foo'];
  @tracked foo = '';
}

class Tab2Controller extends Controller {
  queryParams = ['baz'];
  @tracked baz = '';
}

const TabSearchParams = <template>
  <IonTabs data-pageid="tab-search-params">
    <IonRouterOutlet id="tab-search-params-outlet" />
    <IonTabBar slot="bottom">
      <IonTabButton
        @tab="tab1"
        @href="/tab-search-params/tab1?foo=bar"
      ><IonLabel>Tab1</IonLabel></IonTabButton>
      <IonTabButton
        @tab="tab2"
        @href="/tab-search-params/tab2?baz=qux"
      ><IonLabel>Tab2</IonLabel></IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>;

const TabSearchTab1: TOC<{ Args: { controller: Tab1Controller } }> = <template>
  <IonPage data-pageid="tab-search-tab1">
    <IonHeader><IonToolbar><IonTitle>Tab 1</IonTitle></IonToolbar></IonHeader>
    <IonContent><div id="tab1-foo-value">{{@controller.foo}}</div></IonContent>
  </IonPage>
</template>;

const TabSearchTab2: TOC<{ Args: { controller: Tab2Controller } }> = <template>
  <IonPage data-pageid="tab-search-tab2">
    <IonHeader><IonToolbar><IonTitle>Tab 2</IonTitle></IonToolbar></IonHeader>
    <IonContent><div id="tab2-baz-value">{{@controller.baz}}</div></IonContent>
  </IonPage>
</template>;

export const tabSearchParams: Feature = {
  map() {
    this.route('tab-search-params', function () {
      this.route('tab1');
      this.route('tab2');
    });
  },
  registrations: {
    'template:tab-search-params': TabSearchParams,
    'route:tab-search-params.index': redirectTo(
      '/tab-search-params/tab1?foo=bar',
    ),
    'controller:tab-search-params.tab1': Tab1Controller,
    'controller:tab-search-params.tab2': Tab2Controller,
    'template:tab-search-params.tab1': TabSearchTab1,
    'template:tab-search-params.tab2': TabSearchTab2,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// stale-view-cleanup
// ---------------------------------------------------------------------------------------------------------------

class GoToTarget extends Component {
  @service('router') declare router: RouterService;
  go = (): void => {
    void this.router.transitionTo('/stale-view-cleanup/target');
  };
  <template>
    <button id="go-to-target" type="button" {{on "click" this.go}}>Go to Target</button>
  </template>
}

export const staleViewCleanup: Feature = {
  map() {
    this.route('stale-view-cleanup', function () {
      this.route('non-ionpage');
      this.route('target');
    });
  },
  registrations: {
    // The route element is a bare `IonRouterOutlet`, and neither child has an `IonPage`.
    'template:stale-view-cleanup': <template><IonRouterOutlet /></template>,
    'template:stale-view-cleanup.non-ionpage': <template>
      <div data-testid="non-ionpage-source">
        <h1>Non-IonPage Source</h1>
        <GoToTarget />
      </div>
    </template>,
    'template:stale-view-cleanup.target': <template>
      <div data-testid="non-ionpage-target">
        <div data-testid="target-loaded">Target page loaded</div>
      </div>
    </template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// dynamic-ionpage-classnames
// ---------------------------------------------------------------------------------------------------------------

class DynamicClassPage extends Component {
  @tracked styleClass = 'initial-class';
  addClass = (): void => {
    this.styleClass = 'other-class';
  };
  <template>
    <IonPage
      @class={{this.styleClass}}
      data-pageid="dynamic-ionpage-classnames"
    >
      <IonHeader>
        <IonToolbar>
          <IonTitle>Dynamic Ionpage Classnames</IonTitle>
          <button slot="end" type="button" {{on "click" this.addClass}}>Add
            Class</button>
        </IonToolbar>
      </IonHeader>
      <IonContent class="ion-padding" />
    </IonPage>
  </template>
}

export const dynamicIonpageClassnames: Feature = {
  map() {
    this.route('dynamic-ionpage-classnames');
  },
  registrations: {
    'template:dynamic-ionpage-classnames': DynamicClassPage,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// tab-history-isolation
// ---------------------------------------------------------------------------------------------------------------

const TabHistoryIsolation = <template>
  <IonTabs>
    <IonRouterOutlet id="tab-history-isolation" />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="tab-a" @href="/tab-history-isolation/a"><IonLabel>Tab
          A</IonLabel></IonTabButton>
      <IonTabButton @tab="tab-b" @href="/tab-history-isolation/b"><IonLabel>Tab
          B</IonLabel></IonTabButton>
      <IonTabButton @tab="tab-c" @href="/tab-history-isolation/c"><IonLabel>Tab
          C</IonLabel></IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>;

function isolationTab(letter: 'a' | 'b' | 'c') {
  const upper = letter.toUpperCase();
  return <template>
    <IonPage data-pageid="tab-{{letter}}">
      <IonHeader>
        <IonToolbar>
          <IonButtons slot="start"><IonBackButton /></IonButtons>
          <IonTitle>Tab {{upper}}</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent>
        Tab
        {{upper}}
        <IonButton
          @routerLink="/tab-history-isolation/{{letter}}/details"
          id="go-to-{{letter}}-details"
        >Go to {{upper}} Details</IonButton>
      </IonContent>
    </IonPage>
  </template>;
}

function isolationDetails(letter: 'a' | 'b' | 'c') {
  const upper = letter.toUpperCase();
  return <template>
    <IonPage data-pageid="tab-{{letter}}-details">
      <IonHeader>
        <IonToolbar>
          <IonButtons slot="start"><IonBackButton /></IonButtons>
          <IonTitle>Tab {{upper}} Details</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent>Tab {{upper}} Details</IonContent>
    </IonPage>
  </template>;
}

export const tabHistoryIsolation: Feature = {
  map() {
    this.route('tab-history-isolation', function () {
      for (const l of ['a', 'b', 'c']) {
        this.route(l);
        this.route(`${l}-details`, { path: `${l}/details` });
      }
    });
  },
  registrations: {
    'template:tab-history-isolation': TabHistoryIsolation,
    'route:tab-history-isolation.index': redirectTo('/tab-history-isolation/a'),
    'template:tab-history-isolation.a': isolationTab('a'),
    'template:tab-history-isolation.b': isolationTab('b'),
    'template:tab-history-isolation.c': isolationTab('c'),
    'template:tab-history-isolation.a-details': isolationDetails('a'),
    'template:tab-history-isolation.b-details': isolationDetails('b'),
    'template:tab-history-isolation.c-details': isolationDetails('c'),
  },
};

// ---------------------------------------------------------------------------------------------------------------
// content-change-navigation (issue 28878)
// ---------------------------------------------------------------------------------------------------------------

/** Clearing the items swaps the `IonPage` for another one (React: a different `key`). */
class ContentChangeList extends Component {
  @service('router') declare router: RouterService;
  @tracked items = ['Item 1', 'Item 2', 'Item 3'];

  clearItemsAndNavigate = (): void => {
    this.items = [];
    void this.router.transitionTo('/content-change-navigation/home');
  };

  <template>
    {{#if this.items.length}}
      <IonPage data-pageid="list-page">
        <IonHeader>
          <IonToolbar>
            <IonButtons slot="start"><IonBackButton
                @defaultHref="/content-change-navigation/home"
              /></IonButtons>
            <IonTitle>Item List</IonTitle>
          </IonToolbar>
        </IonHeader>
        <IonContent>
          <IonList>
            {{#each this.items as |item|}}
              <IonItem><IonLabel>{{item}}</IonLabel></IonItem>
            {{/each}}
          </IonList>
          <br />
          <IonButton
            {{on "click" this.clearItemsAndNavigate}}
            data-testid="clear-and-navigate"
          >Remove all items and navigate to home</IonButton>
        </IonContent>
      </IonPage>
    {{else}}
      <IonPage data-pageid="list-empty-page">
        <IonHeader>
          <IonToolbar>
            <IonButtons slot="start"><IonBackButton
                @defaultHref="/content-change-navigation/home"
              /></IonButtons>
            <IonTitle>Empty List</IonTitle>
          </IonToolbar>
        </IonHeader>
        <IonContent>
          <div data-testid="empty-view">There are no items</div>
          <IonButton
            @routerLink="/content-change-navigation/home"
            data-testid="go-home-from-empty"
          >Go Home</IonButton>
        </IonContent>
      </IonPage>
    {{/if}}
  </template>
}

export const contentChangeNavigation: Feature = {
  map() {
    this.route('content-change-navigation', function () {
      this.route('home');
      this.route('list');
    });
  },
  registrations: {
    'template:content-change-navigation': <template>
      <IonRouterOutlet />
    </template>,
    'route:content-change-navigation.index': redirectTo(
      'content-change-navigation.home',
    ),
    'template:content-change-navigation.home': <template>
      <IonPage data-pageid="content-nav-home">
        <IonHeader><IonToolbar><IonTitle
            >Home</IonTitle></IonToolbar></IonHeader>
        <IonContent>
          <div data-testid="home-content">Home Page Content</div>
          <IonButton
            @routerLink="/content-change-navigation/list"
            data-testid="go-to-list"
          >Go to list page</IonButton>
        </IonContent>
      </IonPage>
    </template>,
    'template:content-change-navigation.list': ContentChangeList,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// redirect-params (issues 23743, 30081)
// ---------------------------------------------------------------------------------------------------------------

const Simple: TOC<{ Args: { title: string }; Blocks: { default: [] } }> =
  <template>
    <IonHeader><IonToolbar><IonTitle
        >{{@title}}</IonTitle></IonToolbar></IonHeader>
    <IonContent>{{yield}}</IonContent>
  </template>;

const orUndefined = (value: string | undefined) => value || 'undefined';

type IdPage = TOC<{ Args: { model: { id: string } } }>;

const Tab1WithParam: IdPage = <template>
  <IonPage data-pageid="tab1-with-param">
    <Simple @title="Tab 1">
      <div data-testid="param-value">{{@model.id}}</div>
      <div id="param-display">Tab 1 with param: {{orUndefined @model.id}}</div>
    </Simple>
  </IonPage>
</template>;

const FlatDetails: IdPage = <template>
  <IonPage data-pageid="details-page">
    <Simple @title="Details">
      <div data-testid="detail-param-value">{{@model.id}}</div>
      <div id="detail-display">Detail ID: {{orUndefined @model.id}}</div>
    </Simple>
  </IonPage>
</template>;

export const redirectParams: Feature = {
  map() {
    this.route('redirect-params', function () {
      this.route('tabs', function () {
        this.route('tab1', { path: 'tab1/:id' });
        this.route('tab2');
        this.route('catch-all', { path: '*path' });
      });
      this.route('flat', function () {
        this.route('home');
        this.route('details', { path: 'details/:id' });
        this.route('catch-all', { path: '*path' });
      });
    });
  },
  registrations: {
    'template:redirect-params': <template><IonRouterOutlet /></template>,
    'template:redirect-params.index': <template>
      <IonPage data-pageid="redirect-params-landing">
        <Simple @title="Redirect Params Test">
          <IonButton
            @routerLink="/redirect-params/tabs"
            id="go-to-tabs-scenario"
          >Tabs Scenario</IonButton>
          <IonButton
            @routerLink="/redirect-params/flat"
            id="go-to-flat-scenario"
          >Flat Outlet Scenario</IonButton>
        </Simple>
      </IonPage>
    </template>,
    'template:redirect-params.tabs': <template>
      <IonTabs data-pageid="redirect-params-tabs">
        <IonRouterOutlet />
        <IonTabBar slot="bottom">
          <IonTabButton
            @tab="tab1"
            @href="/redirect-params/tabs/tab1/TESTING"
          ><IonLabel>Tab1</IonLabel></IonTabButton>
          <IonTabButton @tab="tab2" @href="/redirect-params/tabs/tab2"><IonLabel
            >Tab2</IonLabel></IonTabButton>
        </IonTabBar>
      </IonTabs>
    </template>,
    // React's `<Route path="*">` also matches the outlet's own path; Ember needs the index route too.
    'route:redirect-params.tabs.index': redirectTo('redirect-params.tabs.tab2'),
    'route:redirect-params.tabs.catch-all': redirectTo(
      'redirect-params.tabs.tab2',
    ),
    'route:redirect-params.tabs.tab1': ParamsRoute,
    'template:redirect-params.tabs.tab1': Tab1WithParam,
    'template:redirect-params.tabs.tab2': <template>
      <IonPage data-pageid="tab2-page">
        <Simple @title="Tab 2">
          <div data-testid="tab2-loaded">Tab 2 loaded</div>
          <IonButton
            @routerLink="/redirect-params/tabs/tab1/TESTING"
            id="go-to-tab1"
          >Go to Tab 1 with param</IonButton>
        </Simple>
      </IonPage>
    </template>,
    'template:redirect-params.flat': <template><IonRouterOutlet /></template>,
    'route:redirect-params.flat.index': redirectTo('redirect-params.flat.home'),
    'route:redirect-params.flat.catch-all': redirectTo(
      'redirect-params.flat.home',
    ),
    'template:redirect-params.flat.home': <template>
      <IonPage data-pageid="home-page">
        <Simple @title="Home">
          <div data-testid="home-loaded">Home loaded</div>
          <IonButton
            @routerLink="/redirect-params/flat/details/42"
            id="go-to-details-42"
          >Go to Details 42</IonButton>
          <IonButton
            @routerLink="/redirect-params/flat/details/99"
            id="go-to-details-99"
          >Go to Details 99</IonButton>
          <IonButton
            @routerLink="/redirect-params/flat/this-route-does-not-exist"
            id="go-to-non-existing"
          >Go to Non-Existing Route</IonButton>
        </Simple>
      </IonPage>
    </template>,
    'route:redirect-params.flat.details': ParamsRoute,
    'template:redirect-params.flat.details': FlatDetails,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// index-route-reuse
// ---------------------------------------------------------------------------------------------------------------

/** `TabNOutlet`: an `IonPage` around a nested (non-page) outlet. */
const PageWithOutlet = <template>
  <IonPage><IonRouterOutlet /></IonPage>
</template>;

function irrHome(n: number, detail: boolean) {
  return <template>
    <IonPage data-pageid="irr-tab{{n}}-home">
      <Simple @title="Tab {{n}} Home">
        <div data-testid="irr-tab{{n}}-home-content">Tab
          {{n}}
          Index Route Content</div>
        {{#if detail}}
          <IonButton
            @routerLink="/index-route-reuse/tab{{n}}/detail"
            id="irr-tab{{n}}-detail-btn"
          >Go to Tab {{n}} Detail</IonButton>
        {{/if}}
      </Simple>
    </IonPage>
  </template>;
}

function irrDetail(n: number) {
  return <template>
    <IonPage data-pageid="irr-tab{{n}}-detail">
      <IonHeader>
        <IonToolbar>
          <IonButtons slot="start"><IonBackButton
              @defaultHref="/index-route-reuse/tab{{n}}"
            /></IonButtons>
          <IonTitle>Tab {{n}} Detail</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent><div data-testid="irr-tab{{n}}-detail-content">Tab
          {{n}}
          Detail Content</div></IonContent>
    </IonPage>
  </template>;
}

export const indexRouteReuse: Feature = {
  map() {
    this.route('index-route-reuse', function () {
      this.route('tab1', function () {
        this.route('detail');
      });
      this.route('tab2', function () {
        this.route('detail');
      });
      // A function, even empty, gives `tab3` an index route (React's `<Route index>`).
      this.route('tab3', function () {});
    });
  },
  registrations: {
    'template:index-route-reuse': <template>
      <IonTabs>
        <IonRouterOutlet />
        <IonTabBar slot="bottom">
          <IonTabButton @tab="tab1" @href="/index-route-reuse/tab1"><IonLabel
            >Tab 1</IonLabel></IonTabButton>
          <IonTabButton @tab="tab2" @href="/index-route-reuse/tab2"><IonLabel
            >Tab 2</IonLabel></IonTabButton>
          <IonTabButton @tab="tab3" @href="/index-route-reuse/tab3"><IonLabel
            >Tab 3</IonLabel></IonTabButton>
        </IonTabBar>
      </IonTabs>
    </template>,
    'route:index-route-reuse.index': redirectTo('index-route-reuse.tab1'),
    'template:index-route-reuse.tab1': PageWithOutlet,
    'template:index-route-reuse.tab1.index': irrHome(1, true),
    'template:index-route-reuse.tab1.detail': irrDetail(1),
    'template:index-route-reuse.tab2': PageWithOutlet,
    'template:index-route-reuse.tab2.index': irrHome(2, true),
    'template:index-route-reuse.tab2.detail': irrDetail(2),
    'template:index-route-reuse.tab3': PageWithOutlet,
    'template:index-route-reuse.tab3.index': irrHome(3, false),
  },
};
