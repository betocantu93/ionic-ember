/**
 * Pages of the `@ionic/react` test app (`react/test/base/src/pages`) that need a router: TabsDirectNavigation and
 * overlay-components/ModalSheetChildRoute.
 */
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import type { TOC } from '@ember/component/template-only';
import {
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButton,
  IonLabel,
  IonModal,
  IonTabs,
  IonTabBar,
  IonTabButton,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { redirectTo } from '../routes.ts';
import type { Feature } from './index.gts';

// ---------------------------------------------------------------------------------------------------------------
// tabs-direct-navigation
// ---------------------------------------------------------------------------------------------------------------

const TabPage: TOC<{ Args: { title: string; testid: string } }> = <template>
  <IonPage>
    <IonHeader><IonToolbar><IonTitle
        >{{@title}}</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <div data-testid={{@testid}}>{{@title}} Content</div>
    </IonContent>
  </IonPage>
</template>;

export const tabsDirectNavigation: Feature = {
  map() {
    this.route('tabs-direct-navigation', function () {
      this.route('home');
      this.route('radio');
      this.route('library');
      this.route('search');
    });
  },
  registrations: {
    'template:tabs-direct-navigation': <template>
      <IonTabs data-testid="tabs-direct-navigation">
        <IonRouterOutlet />
        <IonTabBar slot="bottom" data-testid="tab-bar">
          <IonTabButton
            @tab="home"
            @href="/tabs-direct-navigation/home"
            data-testid="home-tab"
          ><IonLabel>Home</IonLabel></IonTabButton>
          <IonTabButton
            @tab="radio"
            @href="/tabs-direct-navigation/radio"
            data-testid="radio-tab"
          ><IonLabel>Radio</IonLabel></IonTabButton>
          <IonTabButton
            @tab="library"
            @href="/tabs-direct-navigation/library"
            data-testid="library-tab"
          ><IonLabel>Library</IonLabel></IonTabButton>
          <IonTabButton
            @tab="search"
            @href="/tabs-direct-navigation/search"
            data-testid="search-tab"
          ><IonLabel>Search</IonLabel></IonTabButton>
        </IonTabBar>
      </IonTabs>
    </template>,
    'route:tabs-direct-navigation.index': redirectTo(
      'tabs-direct-navigation.home',
    ),
    'template:tabs-direct-navigation/home': <template>
      <TabPage @title="Home" @testid="home-content" />
    </template>,
    'template:tabs-direct-navigation/radio': <template>
      <TabPage @title="Radio" @testid="radio-content" />
    </template>,
    'template:tabs-direct-navigation/library': <template>
      <TabPage @title="Library" @testid="library-content" />
    </template>,
    'template:tabs-direct-navigation/search': <template>
      <TabPage @title="Search" @testid="search-content" />
    </template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// overlay-components/modal-sheet-child-route (issue 30700)
// ---------------------------------------------------------------------------------------------------------------

/** Parent page with counter buttons and a nested router outlet. */
class ModalSheetChildRouteParent extends Component {
  @tracked count = 0;
  decrement = (): void => {
    this.count--;
  };
  increment = (): void => {
    this.count++;
  };

  <template>
    <IonPage>
      <IonHeader><IonToolbar><IonTitle>Parent Page with Nested Route</IonTitle></IonToolbar></IonHeader>
      <IonContent class="ion-padding">
        <div
          style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px"
        >
          <IonButton
            id="decrement-btn"
            {{on "click" this.decrement}}
          >-</IonButton>
          <p id="background-action-count">{{this.count}}</p>
          <IonButton
            id="increment-btn"
            {{on "click" this.increment}}
          >+</IonButton>
        </div>
      </IonContent>
      <IonRouterOutlet />
    </IonPage>
  </template>
}

const BREAKPOINTS = [0.2, 0.5, 0.7];

/**
 * React mounts the parent inside the `overlay-components` tabs; here `overlay-components` has no template, so the
 * parent renders in the root outlet.
 */
export const modalSheetChildRoute: Feature = {
  map() {
    this.route('overlay-components', function () {
      this.route('modal-sheet-child-route', function () {
        this.route('child');
      });
    });
  },
  registrations: {
    'template:overlay-components/modal-sheet-child-route': <template>
      <ModalSheetChildRouteParent />
    </template>,
    'template:overlay-components/modal-sheet-child-route/child': <template>
      <IonPage>
        <IonModal
          @isOpen={{true}}
          @breakpoints={{BREAKPOINTS}}
          @initialBreakpoint={{0.5}}
          @showBackdrop={{false}}
        >
          <IonHeader><IonToolbar><IonTitle>Modal in Child Route</IonTitle></IonToolbar></IonHeader>
          <IonContent class="ion-padding">
            <p id="modal-content-loaded">Modal content loaded in child route</p>
          </IonContent>
        </IonModal>
      </IonPage>
    </template>,
  },
};
