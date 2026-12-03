/**
 * `react-router/test/base/src/root-splat-sibling/RootSplatSiblingApp.tsx` (issue 31477): a container page with tabs
 * in the root outlet, next to a more specific sibling (`/feed/:id`) that is pushed over the whole tab bar. Upstream
 * serves it as a separate app under its own basename, since a root catch-all would swallow every other page; so
 * does this one (`index.html` picks it by pathname).
 *
 * React's root `/*` route renders the tabs, whose outlet matches `/feed` and `/profile`. Ember nests the tab routes
 * under a route at `/` instead: the URLs and the outlets are the same.
 */
import './setup.ts';
import EmberApp from 'ember-strict-application-resolver';
import EmberRouter from '@ember/routing/router';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import type { TOC } from '@ember/component/template-only';
import {
  IonApp,
  IonBackButton,
  IonButtons,
  IonContent,
  IonHeader,
  IonItem,
  IonLabel,
  IonList,
  IonPage,
  IonTabBar,
  IonTabButton,
  IonTabs,
  IonTitle,
  IonToolbar,
} from 'ionic-ember';
import { IonRouterOutlet } from '#src/index.ts';
import { ParamsRoute, redirectTo } from '../tests/helpers/routes.ts';

export const ROOT_SPLAT_SIBLING_BASENAME = '/root-splat-sibling';

/** Stamped on the tabs page like upstream's; only the `/*` spelling exists here. */
const splatPath = '/*';

/** A fresh mount gets a fresh instance id, which tells a remount apart from a reveal. */
let instanceCounter = 0;

class Tabs extends Component {
  instanceId = `tabs-${++instanceCounter}`;

  <template>
    <IonTabs
      data-pageid="root-splat-sibling-tabs"
      data-instance={{this.instanceId}}
      data-splat={{splatPath}}
    >
      <IonRouterOutlet id="root-splat-sibling-tabs-outlet" />
      <IonTabBar slot="bottom">
        <IonTabButton @tab="feed" @href="/feed" data-testid="tab-feed">
          <IonLabel>Feed</IonLabel>
        </IonTabButton>
        <IonTabButton @tab="profile" @href="/profile" data-testid="tab-profile">
          <IonLabel>Profile</IonLabel>
        </IonTabButton>
      </IonTabBar>
    </IonTabs>
  </template>
}

class FeedTab extends Component {
  @tracked count = 0;
  increment = () => this.count++;

  <template>
    <IonPage data-pageid="root-splat-sibling-feed">
      <IonHeader><IonToolbar><IonTitle>Feed</IonTitle></IonToolbar></IonHeader>
      <IonContent>
        <IonList>
          <IonItem
            @button={{true}}
            data-testid="increment"
            {{on "click" this.increment}}
          >
            <IonLabel>Increment</IonLabel>
          </IonItem>
          <IonItem
            @detail={{true}}
            @routerLink="/feed/12"
            data-testid="open-detail"
          >
            <IonLabel>Open item 12</IonLabel>
          </IonItem>
        </IonList>
        <div data-testid="count">{{this.count}}</div>
      </IonContent>
    </IonPage>
  </template>
}

const ProfileTab = <template>
  <IonPage data-pageid="root-splat-sibling-profile">
    <IonHeader><IonToolbar><IonTitle>Profile</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <div data-testid="profile-content">Profile</div>
    </IonContent>
  </IonPage>
</template>;

const Detail: TOC<{ Args: { model: { id: string } } }> = <template>
  <IonPage data-pageid="root-splat-sibling-detail">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton
            @defaultHref="/feed"
          /></IonButtons>
        <IonTitle>Detail</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <div data-testid="detail-id">{{@model.id}}</div>
    </IonContent>
  </IonPage>
</template>;

class Router extends EmberRouter {
  location = 'history';
  rootURL = `${ROOT_SPLAT_SIBLING_BASENAME}/`;
}

Router.map(function () {
  this.route('detail', { path: '/feed/:id' });
  this.route('tabs', { path: '/' }, function () {
    this.route('feed');
    this.route('profile');
  });
});

export class App extends EmberApp {
  modules = {
    './router': Router,
    './templates/application': {
      default: <template>
        <IonApp><IonRouterOutlet id="root-splat-sibling-outlet" /></IonApp>
      </template>,
    },
    './routes/detail': { default: ParamsRoute },
    './templates/detail': { default: Detail },
    './templates/tabs': { default: Tabs },
    './routes/tabs/index': { default: redirectTo('tabs.feed') },
    './templates/tabs/feed': { default: FeedTab },
    './templates/tabs/profile': { default: ProfileTab },
  };
}
