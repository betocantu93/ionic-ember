/** `react-router/test/base/src/pages/routing/*`: `/routing` (split pane + menu) with tabs inside. */
import { service } from '@ember/service';
import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';
import Controller from '@ember/controller';
import Component from '@glimmer/component';
import Route from '@ember/routing/route';
import { LinkTo } from '@ember/routing';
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
  IonMenu,
  IonMenuToggle,
  IonSplitPane,
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
  IonTabs,
  IonTabBar,
  IonTabButton,
  useIonRouter,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { ParamsRoute, redirectTo } from '../routes.ts';
import type { Feature } from './index.gts';
import type IonRouterService from '#src/services/ion-router.ts';

type Params = { model: { id: string } };

const appPages = [
  { title: 'Tabs', url: '/routing/tabs' },
  { title: 'Favorites', url: '/routing/favorites' },
  { title: 'Other Page', url: '/routing/otherpage' },
  { title: 'Home with redirect', url: '/routing/redirect' },
  { title: 'Home with router', url: '/routing/redirect-routing' },
];

const Menu = <template>
  <IonMenu @contentId="main" @type="overlay">
    <IonContent>
      <IonList id="inbox-list">
        <IonListHeader>Menu</IonListHeader>
        {{#each appPages as |appPage|}}
          <IonMenuToggle @autoHide={{false}}>
            <IonItem
              @routerLink={{appPage.url}}
              @routerDirection="none"
              @lines="none"
              @detail={{false}}
            >
              <IonLabel>{{appPage.title}}</IonLabel>
            </IonItem>
          </IonMenuToggle>
        {{/each}}
      </IonList>
    </IonContent>
  </IonMenu>
</template>;

/** React renders `<IonSplitPane>` straight into the root outlet; here the root outlet's page holds it. */
const Routing = <template>
  <IonPage data-pageid="routing">
    <IonSplitPane @contentId="main">
      <Menu />
      <IonRouterOutlet id="main" />
    </IonSplitPane>
  </IonPage>
</template>;

const Tabs = <template>
  <IonTabs>
    <IonRouterOutlet id="tabs" />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="home" @href="/routing/tabs/home">
        <IonLabel>Home</IonLabel>
      </IonTabButton>
      <IonTabButton @tab="settings" @href="/routing/tabs/settings">
        <IonLabel>Settings</IonLabel>
      </IonTabButton>
      <IonTabButton @tab="tab3" @href="/routing/tabs/tab3">
        <IonLabel>Tab 3</IonLabel>
      </IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>;

const MenuHeader: TOC<{ Args: { title: string } }> = <template>
  <IonHeader>
    <IonToolbar>
      <IonButtons slot="start"><IonMenuButton /></IonButtons>
      <IonTitle>{{@title}}</IonTitle>
    </IonToolbar>
  </IonHeader>
</template>;

class Tab1 extends Component {
  @service('ion-router') declare ionRouter: IonRouterService;
  json = (value: unknown) => JSON.stringify(value);
  goToDetails = () => this.ionRouter.push('/routing/tabs/home/details/1');
  <template>
    <IonPage id="home" data-pageid="home-page">
      <MenuHeader @title="Home" />
      <IonContent>
        <IonList>
          <IonItem @routerLink="/routing/tabs/home/details/1"><IonLabel>Details
              1</IonLabel></IonItem>
          <IonItem @routerLink="/routing/tabs/home/details/1"><IonLabel>Details
              1 (alt)</IonLabel></IonItem>
          <IonItem
            @routerLink="/routing/tabs/home/details/1?hello=there"
          ><IonLabel>Details 1 with Query Params</IonLabel></IonItem>
          <IonItem @routerLink="/routing/tabs/settings/details/1"><IonLabel
            >Details 1 on settings</IonLabel></IonItem>
          <IonItem @routerLink="/routing/otherpage"><IonLabel>Other Page</IonLabel></IonItem>
        </IonList>

        <LinkTo @route="routing.tabs.home-details" @model="1">Go to details 1
          via link</LinkTo>
        <IonButton {{on "click" this.goToDetails}}>Go to details 1 via IonRouter</IonButton>
        <LinkTo @route="routing.tabs.settings-details" @model="1">Go to details
          1 on settings</LinkTo>
        CanGoBack:
        <span data-testid="can-go-back">{{this.json
            (this.ionRouter.canGoBack)
          }}</span>
        RouteInfo:
        <span data-testid="route-info">{{this.json
            this.ionRouter.routeInfo
          }}</span>
      </IonContent>
    </IonPage>
  </template>
}

const inc = (id: string) => String(parseInt(id ?? '0', 10) + 1);

class DetailsController extends Controller {
  queryParams = ['hello'];
  @tracked hello: string | null = null;
}

const Details: TOC<{ Args: Params & { controller: DetailsController } }> =
  <template>
    <IonPage data-pageid="home-details-page-{{@model.id}}">
      <IonHeader>
        <IonToolbar>
          <IonButtons slot="start"><IonBackButton /></IonButtons>
          <IonTitle>Details</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent>
        <IonLabel data-testid="details-label">Details {{@model.id}}</IonLabel>
        {{#if @controller.hello}}
          <IonLabel data-testid="query-label">Query Params: ?hello={{@controller.hello}}</IonLabel>
        {{/if}}
        <IonButton @routerLink="/routing/tabs/home/details/{{inc @model.id}}">
          <IonLabel>Go to Details {{inc @model.id}}</IonLabel>
        </IonButton>
        <IonButton @routerLink="/routing/tabs/settings/details/1">
          <IonLabel>Go to Settings Details 1</IonLabel>
        </IonButton>
        <input data-testid="details-input" aria-label="Details input" />
      </IonContent>
    </IonPage>
  </template>;

const Tab2 = <template>
  <IonPage data-pageid="settings-page">
    <MenuHeader @title="Settings" />
    <IonContent>
      <IonList>
        <IonItem @routerLink="/routing/tabs/settings/details/1"><IonLabel
          >Settings Details 1</IonLabel></IonItem>
        <IonItem @routerLink="/routing/tabs/settings/details/2"><IonLabel
          >Settings Details 2</IonLabel></IonItem>
      </IonList>
    </IonContent>
  </IonPage>
</template>;

const SettingsDetails: TOC<{ Args: Params }> = <template>
  <IonPage data-pageid="settings-details-page-{{@model.id}}">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton
            @defaultHref="/routing/tabs/settings"
          /></IonButtons>
        <IonTitle>Settings Details</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <IonLabel data-testid="details-label">Details {{@model.id}}</IonLabel>
      <IonButton @routerLink="/routing/tabs/settings/details/{{inc @model.id}}">
        <IonLabel>Go to Settings Details {{inc @model.id}}</IonLabel>
      </IonButton>
    </IonContent>
  </IonPage>
</template>;

const Tab3 = <template>
  <IonPage data-pageid="tab3-page">
    <MenuHeader @title="Tab 3" />
    <IonContent>
      <IonButton @routerLink="/routing/otherpage">Go to Other Page</IonButton>
    </IonContent>
  </IonPage>
</template>;

const NotFoundTabs = <template>
  <IonPage data-pageid="not-found-tabs"><IonContent><div>Not found in tabs.tsx</div></IonContent></IonPage>
</template>;

const Favorites = <template>
  <IonPage data-pageid="favorites-page">
    <MenuHeader @title="Favorites" />
    <IonContent />
  </IonPage>
</template>;

const OtherPage = <template>
  <IonPage data-pageid="other-page">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>OtherPage</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <IonButton @routerLink="/routing/tabs/tab3">Go to tab3</IonButton>
    </IonContent>
  </IonPage>
</template>;

const NotFound = <template>
  <IonPage data-pageid="not-found"><IonContent><div>Not found in routing.tsx</div></IonContent></IonPage>
</template>;

/** React's `PropsTest` keeps `count` in the component that renders the outlet; here a service holds it. */
class PropsState extends Service {
  @tracked count = 1;
}

const PropsTest = <template><IonRouterOutlet @ionPage={{true}} /></template>;

class InnerPropsTest extends Component {
  @service('props-state') declare state: PropsState;
  increment = () => this.state.count++;
  <template>
    <IonPage data-pageid="props-test">
      <IonHeader><IonToolbar><IonTitle
          >PropsTest</IonTitle></IonToolbar></IonHeader>
      <IonContent>
        <div data-testid="count-label">Count: {{this.state.count}}</div>
        <IonButton {{on "click" this.increment}}>Increment</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

/** `RedirectRouting`: `ionRouter.push('/routing/tabs', 'none')` instead of rendering. */
class RedirectRoutingRoute extends Route {
  beforeModel(): void {
    useIonRouter(this).push('/routing/tabs', 'none');
  }
}

export const routing: Feature = {
  map() {
    this.route('routing', function () {
      this.route('tabs', function () {
        this.route('home');
        this.route('home-details', { path: 'home/details/:id' });
        this.route('settings');
        this.route('settings-details', { path: 'settings/details/:id' });
        this.route('tab3');
        this.route('redirect');
        this.route('not-found', { path: '*path' });
      });
      this.route('favorites');
      this.route('otherpage');
      this.route('propstest', function () {});
      this.route('redirect');
      this.route('redirect-routing');
      this.route('not-found', { path: '*path' });
    });
  },
  registrations: {
    'template:routing': Routing,
    'route:routing.index': redirectTo('routing.tabs'),
    'template:routing/tabs': Tabs,
    'route:routing.tabs.index': redirectTo('routing.tabs.home'),
    'template:routing/tabs/home': Tab1,
    'template:routing/tabs/home-details': Details,
    'route:routing.tabs.home-details': ParamsRoute,
    'controller:routing.tabs.home-details': DetailsController,
    'template:routing/tabs/settings': Tab2,
    'template:routing/tabs/settings-details': SettingsDetails,
    'route:routing.tabs.settings-details': ParamsRoute,
    'template:routing/tabs/tab3': Tab3,
    'route:routing.tabs.redirect': redirectTo('routing.tabs.settings'),
    'template:routing/tabs/not-found': NotFoundTabs,
    'template:routing/favorites': Favorites,
    'template:routing/otherpage': OtherPage,
    'template:routing/propstest': PropsTest,
    'template:routing/propstest/index': InnerPropsTest,
    'service:props-state': PropsState,
    'route:routing.redirect': redirectTo('routing.tabs'),
    'route:routing.redirect-routing': RedirectRoutingRoute,
    'template:routing/not-found': NotFound,
  },
};
