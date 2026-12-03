/**
 * `react-router/test/base/src/root-splat-sibling/RootSplatSiblingApp.tsx`: a container page holding tabs in the root
 * outlet, next to a more specific sibling that gets pushed over the whole tab bar.
 *
 * React serves it as its own app under a basename, because a root catch-all would swallow the shared route tree. It is
 * its own app here too, at the root URL. React's splat container (`/*`, or `*` with `?splat=bare`) is a pathless
 * parent route in Ember, which has only that one spelling: `data-splat` echoes the query so the tests read the same.
 */
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import type { TestContext } from '@ember/test-helpers';
import type { TOC } from '@ember/component/template-only';
import type Owner from '@ember/owner';
import type RouterService from '@ember/routing/router-service';
import {
  IonApp,
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonBackButton,
  IonLabel,
  IonList,
  IonItem,
  IonTabs,
  IonTabBar,
  IonTabButton,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { ParamsRoute, redirectTo } from '../routes.ts';
import { setupRoutes } from '../app.ts';

/** A fresh mount gets a fresh instance id, which tells a remount apart from a reveal. */
let instanceCounter = 0;

class Feed extends Component {
  @tracked count = 0;
  increment = (): void => {
    this.count++;
  };

  <template>
    <IonContent>
      <IonList>
        <IonItem
          @button={{true}}
          data-testid="increment"
          {{on "click" this.increment}}
        ><IonLabel>Increment</IonLabel></IonItem>
        <IonItem
          @detail={{true}}
          @routerLink="/feed/12"
          data-testid="open-detail"
        ><IonLabel>Open item 12</IonLabel></IonItem>
      </IonList>
      <div data-testid="count">{{this.count}}</div>
    </IonContent>
  </template>
}

/** The container page the pathless route renders. */
class Tabs extends Component {
  @service('router') declare router: RouterService;

  instanceId = `tabs-${++instanceCounter}`;
  /** Read at first render, as React reads `?splat` once: navigation drops the query. */
  splat: string;

  constructor(owner: Owner, args: object) {
    super(owner, args);
    this.splat =
      this.router.currentRoute?.queryParams['splat'] === 'bare' ? '*' : '/*';
  }

  <template>
    <IonTabs
      data-pageid="root-splat-sibling-tabs"
      data-instance={{this.instanceId}}
      data-splat={{this.splat}}
    >
      <IonRouterOutlet id="root-splat-sibling-tabs-outlet" />
      <IonTabBar slot="bottom">
        <IonTabButton @tab="feed" @href="/feed" data-testid="tab-feed"><IonLabel
          >Feed</IonLabel></IonTabButton>
        <IonTabButton
          @tab="profile"
          @href="/profile"
          data-testid="tab-profile"
        ><IonLabel>Profile</IonLabel></IonTabButton>
      </IonTabBar>
    </IonTabs>
  </template>
}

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

const Application = <template>
  <IonApp><IonRouterOutlet id="root-splat-sibling-outlet" /></IonApp>
</template>;

/** Registers the app on its own: nothing else shares its root. */
export function setupRootSplatSiblingApp(context: TestContext): void {
  setupRoutes(
    context,
    function () {
      this.route('detail', { path: '/feed/:id' });
      this.route('tabs', { path: '' }, function () {
        this.route('feed');
        this.route('profile');
      });
    },
    {
      'template:application': Application,
      'route:detail': ParamsRoute,
      'template:detail': Detail,
      'template:tabs': <template><Tabs /></template>,
      'route:index': redirectTo('tabs.feed'),
      'route:tabs.index': redirectTo('tabs.feed'),
      'template:tabs/feed': <template>
        <IonPage data-pageid="root-splat-sibling-feed">
          <IonHeader><IonToolbar><IonTitle
              >Feed</IonTitle></IonToolbar></IonHeader>
          <Feed />
        </IonPage>
      </template>,
      'template:tabs/profile': <template>
        <IonPage data-pageid="root-splat-sibling-profile">
          <IonHeader><IonToolbar><IonTitle
              >Profile</IonTitle></IonToolbar></IonHeader>
          <IonContent>
            <div data-testid="profile-content">Profile</div>
          </IonContent>
        </IonPage>
      </template>,
    },
  );
}
