/**
 * Page groups of `react-router/test/base/src/pages` used by the Cypress specs (`tests/e2e/specs`): dynamic-routes,
 * index-param-priority, relative-paths, tab-context.
 */
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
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
  IonMenuButton,
  IonLabel,
  IonList,
  IonItem,
  IonTabs,
  IonTabBar,
  IonTabButton,
} from 'ionic-ember';
import type { IonTabsContextState } from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import type IonRouterService from '#src/services/ion-router.ts';
import { ParamsRoute, redirectTo } from '../routes.ts';
import { Link } from './nav.gts';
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

// ---------------------------------------------------------------------------------------------------------------
// dynamic-routes
// ---------------------------------------------------------------------------------------------------------------

/**
 * `DynamicRoutes.tsx` without the runtime route: Ember's route table is static (ROUTER-REQUIREMENTS R12), so only
 * the routes that exist before "Add Route" are here, and the fallback `<Route element={<Failed />}>` is `*path`.
 */
export const dynamicRoutes: Feature = {
  map() {
    this.route('dynamic-routes', function () {
      this.route('home');
      this.route('failed', { path: '*path' });
    });
  },
  registrations: {
    'template:dynamic-routes': <template><IonRouterOutlet /></template>,
    'route:dynamic-routes.index': redirectTo('dynamic-routes.home'),
    'template:dynamic-routes/home': <template>
      <IonPage data-pageid="dynamic-routes-home">
        <Header @title="HOME" />
        <IonContent>
          <div class="container">
            <Link @to="/dynamic-routes/newRoute">Take me to the newRoute</Link>
          </div>
        </IonContent>
      </IonPage>
    </template>,
    'template:dynamic-routes/failed': <template>
      <IonPage data-pageid="dynamic-routes-failed">
        <Header @title="New Route Failed" />
        <IonContent />
      </IonPage>
    </template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// index-param-priority
// ---------------------------------------------------------------------------------------------------------------

const IppSlug: TOC<{ Args: { model: { slug: string } } }> = <template>
  <IonPage data-pageid="index-param-priority-slug">
    <IonHeader><IonToolbar><IonTitle>Slug:
          {{@model.slug}}</IonTitle></IonToolbar></IonHeader>
    <IonContent class="ion-padding">
      <IonLabel data-testid="slug-page-label">Slug page:
        {{@model.slug}}</IonLabel>
      <IonButton @routerLink="/index-param-priority" id="back-to-index">Back to
        Index</IonButton>
      <IonButton
        @routerLink="/index-param-priority/world"
        id="go-to-another-slug"
      >Go to Slug "world"</IonButton>
    </IonContent>
  </IonPage>
</template>;

export const indexParamPriority: Feature = {
  map() {
    this.route('index-param-priority', function () {
      this.route('slug', { path: ':slug' });
      this.route('notfound', { path: '*path' });
    });
  },
  registrations: {
    'template:index-param-priority': <template>
      <IonPage data-pageid="index-param-priority-root">
        <Header @title="Index Param Priority" />
        <IonContent>
          <IonRouterOutlet id="index-param-priority-outlet" />
        </IonContent>
      </IonPage>
    </template>,
    'template:index-param-priority/index': <template>
      <IonPage data-pageid="index-param-priority-index">
        <Header @title="Index Page" />
        <IonContent class="ion-padding">
          <IonLabel data-testid="index-page-label">This is the index page</IonLabel>
          <IonButton
            @routerLink="/index-param-priority/hello"
            id="go-to-slug"
          >Go to Slug "hello"</IonButton>
          <IonButton
            @routerLink="/index-param-priority/world"
            id="go-to-slug-world"
          >Go to Slug "world"</IonButton>
          <IonButton
            @routerLink="/index-param-priority/deep/nested/path"
            id="go-to-wildcard"
          >Go to Deep Path (wildcard)</IonButton>
        </IonContent>
      </IonPage>
    </template>,
    'route:index-param-priority.slug': ParamsRoute,
    'template:index-param-priority/slug': IppSlug,
    'template:index-param-priority/notfound': <template>
      <IonPage data-pageid="index-param-priority-notfound">
        <Header @title="Not Found" />
        <IonContent class="ion-padding">
          <IonLabel data-testid="notfound-page-label">Page not found (wildcard
            catch-all)</IonLabel>
          <IonButton
            @routerLink="/index-param-priority"
            id="back-to-index-from-notfound"
          >Back to Index</IonButton>
        </IonContent>
      </IonPage>
    </template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// relative-paths
// ---------------------------------------------------------------------------------------------------------------

/** React's relative `page-b`, `*` and `""` routes are nested routes of `relative-paths` here. */
export const relativePaths: Feature = {
  map() {
    this.route('relative-paths', function () {
      this.route('page-a');
      this.route('page-b');
      this.route('catch-all', { path: '*path' });
    });
  },
  registrations: {
    'template:relative-paths': <template><IonRouterOutlet /></template>,
    'template:relative-paths/index': <template>
      <IonPage data-pageid="relative-paths-home">
        <Header @title="Relative Paths Test" @back={{true}} @defaultHref="/" />
        <IonContent>
          <IonList>
            <IonItem @routerLink="/relative-paths/page-a"><IonLabel>Go to Page A
                (absolute path route)</IonLabel></IonItem>
            <IonItem @routerLink="/relative-paths/page-b"><IonLabel>Go to Page B
                (relative path route)</IonLabel></IonItem>
            <IonItem @routerLink="/relative-paths/unknown-page"><IonLabel>Go to
                Unknown Page (catch-all route)</IonLabel></IonItem>
          </IonList>
        </IonContent>
      </IonPage>
    </template>,
    'template:relative-paths/page-a': <template>
      <IonPage data-pageid="relative-paths-page-a">
        <Header @title="Page A" @back={{true}} @defaultHref="/relative-paths" />
        <IonContent>
          <div data-testid="page-a-content">
            This is Page A - route defined with absolute path
          </div>
        </IonContent>
      </IonPage>
    </template>,
    'template:relative-paths/page-b': <template>
      <IonPage data-pageid="relative-paths-page-b">
        <Header @title="Page B" @back={{true}} @defaultHref="/relative-paths" />
        <IonContent>
          <div data-testid="page-b-content">
            This is Page B - route defined with relative path (no leading slash)
          </div>
        </IonContent>
      </IonPage>
    </template>,
    'template:relative-paths/catch-all': <template>
      <IonPage data-pageid="relative-paths-catch-all">
        <Header
          @title="Not Found"
          @back={{true}}
          @defaultHref="/relative-paths"
        />
        <IonContent>
          <div data-testid="catch-all-content">
            This page was not found - caught by relative * route
          </div>
        </IonContent>
      </IonPage>
    </template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// tab-context
// ---------------------------------------------------------------------------------------------------------------

/** `useContext(IonTabsContext)` for the tab pages: the context `<IonTabs as |tabs|>` yields, shared per app. */
class TabsContextHolder {
  @tracked context: IonTabsContextState | undefined;
}
const TABS_CONTEXT = new WeakMap<object, TabsContextHolder>();
function tabsContextFor(owner: object): TabsContextHolder {
  let holder = TABS_CONTEXT.get(owner);
  if (!holder) TABS_CONTEXT.set(owner, (holder = new TabsContextHolder()));
  return holder;
}

class ProvideTabsContext extends Component<{
  Args: { context: IonTabsContextState };
}> {
  @service('ion-router') declare ionRouter: IonRouterService;

  constructor(owner: unknown, args: { context: IonTabsContextState }) {
    super(owner as never, args);
    tabsContextFor(this.ionRouter).context = args.context;
  }

  <template></template>
}

class TabContextPage extends Component<{
  Args: { tab: string; other: string };
}> {
  @service('ion-router') declare ionRouter: IonRouterService;

  get tabContext(): IonTabsContextState | undefined {
    return tabsContextFor(this.ionRouter).context;
  }

  selectOther = (): void => {
    this.tabContext?.selectTab(this.args.other);
  };

  <template>
    <IonPage id="home" data-pageid={{@tab}}>
      <IonHeader>
        <IonToolbar>
          <IonButtons slot="start"><IonMenuButton /></IonButtons>
          <IonTitle>{{@tab}}</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent>
        <div>Page: {{this.tabContext.activeTab}}</div>
        <IonButton {{on "click" this.selectOther}}>Go to {{@other}}</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

export const tabContext: Feature = {
  map() {
    this.route('tab-context', function () {
      this.route('tab1');
      this.route('tab2');
    });
  },
  registrations: {
    'template:tab-context': <template>
      <IonTabs as |tabs|>
        <ProvideTabsContext @context={{tabs}} />
        <IonRouterOutlet id="tabs" />
        <IonTabBar slot="bottom">
          <IonTabButton @tab="tab1" @href="/tab-context/tab1"><IonLabel
            >Tab1</IonLabel></IonTabButton>
          <IonTabButton @tab="tab2" @href="/tab-context/tab2"><IonLabel
            >Tab2</IonLabel></IonTabButton>
        </IonTabBar>
      </IonTabs>
    </template>,
    'route:tab-context.index': redirectTo('tab-context.tab1'),
    'template:tab-context/tab1': <template>
      <TabContextPage @tab="tab1" @other="tab2" />
    </template>,
    'template:tab-context/tab2': <template>
      <TabContextPage @tab="tab2" @other="tab1" />
    </template>,
  },
};
