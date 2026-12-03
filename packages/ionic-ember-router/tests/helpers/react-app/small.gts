/**
 * Small page groups of `react-router/test/base/src/pages`: multi-step-back, replace-action, direction-none-back,
 * multiple-tabs.
 */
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
  IonMenu,
  IonMenuButton,
  IonMenuToggle,
  IonSplitPane,
  IonTabs,
  IonTabBar,
  IonTabButton,
} from 'ionic-ember';
import type { TOC } from '@ember/component/template-only';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { redirectTo } from '../routes.ts';
import { IonRouterPushButton, NavigateButton } from './nav.gts';
import type { Feature } from './index.gts';

/** A route element that is only an `IonRouterOutlet` (React makes it the page of the parent outlet). */
const OutletPage = <template><IonRouterOutlet @ionPage={{true}} /></template>;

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
// multi-step-back
// ---------------------------------------------------------------------------------------------------------------

const MsbA = <template>
  <IonPage data-pageid="multi-step-page-a">
    <Header @title="Page A" />
    <IonContent>
      <NavigateButton id="go-to-b" @to="/multi-step-back/b">Go to Page B</NavigateButton>
    </IonContent>
  </IonPage>
</template>;

const MsbB = <template>
  <IonPage data-pageid="multi-step-page-b">
    <Header @title="Page B" @back={{true}} />
    <IonContent>
      <NavigateButton id="go-to-c" @to="/multi-step-back/c">Go to Page C</NavigateButton>
    </IonContent>
  </IonPage>
</template>;

const MsbC = <template>
  <IonPage data-pageid="multi-step-page-c">
    <Header @title="Page C" @back={{true}} />
    <IonContent>
      <NavigateButton id="go-to-d" @to="/multi-step-back/d">Go to Page D</NavigateButton>
      <NavigateButton id="page-c-go-back-2" @delta={{-2}}>Go Back 2 (to A)</NavigateButton>
    </IonContent>
  </IonPage>
</template>;

const MsbD = <template>
  <IonPage data-pageid="multi-step-page-d">
    <Header @title="Page D" @back={{true}} />
    <IonContent>
      <NavigateButton id="page-d-go-back-2" @delta={{-2}}>Go Back 2 (to B)</NavigateButton>
      <NavigateButton id="page-d-go-back-3" @delta={{-3}}>Go Back 3 (to A)</NavigateButton>
    </IonContent>
  </IonPage>
</template>;

export const multiStepBack: Feature = {
  map() {
    this.route('multi-step-back', function () {
      this.route('a');
      this.route('b');
      this.route('c');
      this.route('d');
    });
  },
  registrations: {
    'template:multi-step-back': OutletPage,
    'template:multi-step-back/a': MsbA,
    'template:multi-step-back/b': MsbB,
    'template:multi-step-back/c': MsbC,
    'template:multi-step-back/d': MsbD,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// replace-action (flat routes in the root outlet)
// ---------------------------------------------------------------------------------------------------------------

const RaPage1 = <template>
  <IonPage data-pageid="page1">
    <Header @title="Page one" @back={{true}} />
    <IonContent>
      <IonButton id="go-to-page2" @routerLink="/replace-action/page2">Goto Page2</IonButton>
    </IonContent>
  </IonPage>
</template>;

const RaPage2 = <template>
  <IonPage data-pageid="page2">
    <Header @title="Page two" @back={{true}} />
    <IonContent>
      <NavigateButton
        id="go-to-page3"
        @to="/replace-action/page3"
        @replace={{true}}
      >Goto Page3</NavigateButton>
    </IonContent>
  </IonPage>
</template>;

const RaPage3 = <template>
  <IonPage data-pageid="page3">
    <Header
      @title="Page three"
      @back={{true}}
      @defaultHref="/replace-action/page1"
    />
    <IonContent>
      <p>Page 3</p>
      <IonRouterPushButton
        id="replace-to-page1"
        @to="/replace-action/page1"
        @direction="none"
        @action="replace"
      >Replace to Page1</IonRouterPushButton>
    </IonContent>
  </IonPage>
</template>;

export const replaceAction: Feature = {
  map() {
    this.route('replace-action', function () {
      this.route('page1');
      this.route('page2');
      this.route('page3');
    });
  },
  registrations: {
    'route:replace-action.index': redirectTo('replace-action.page1'),
    'template:replace-action/page1': RaPage1,
    'template:replace-action/page2': RaPage2,
    'template:replace-action/page3': RaPage3,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// direction-none-back
// ---------------------------------------------------------------------------------------------------------------

const DnbA = <template>
  <IonPage data-pageid="direction-none-page-a">
    <Header @title="Page A" />
    <IonContent>
      <IonButton id="go-forward" @routerLink="/direction-none-back/b">Go to B
        (forward)</IonButton>
      <IonButton
        id="go-none"
        @routerLink="/direction-none-back/b"
        @routerDirection="none"
      >Go to B (none)</IonButton>
    </IonContent>
  </IonPage>
</template>;

const DnbB = <template>
  <IonPage data-pageid="direction-none-page-b">
    <Header
      @title="Page B"
      @back={{true}}
      @defaultHref="/direction-none-back/fallback"
    />
    <IonContent><p>Page B content</p></IonContent>
  </IonPage>
</template>;

const DnbFallback = <template>
  <IonPage data-pageid="direction-none-fallback">
    <Header @title="Fallback (defaultHref)" />
    <IonContent><p>This page should NOT be reached via back button if history
        exists</p></IonContent>
  </IonPage>
</template>;

export const directionNoneBack: Feature = {
  map() {
    this.route('direction-none-back', function () {
      this.route('a');
      this.route('b');
      this.route('fallback');
    });
  },
  registrations: {
    'template:direction-none-back': OutletPage,
    'route:direction-none-back.index': redirectTo('direction-none-back.a'),
    'template:direction-none-back/a': DnbA,
    'template:direction-none-back/b': DnbB,
    'template:direction-none-back/fallback': DnbFallback,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// multiple-tabs (pages/muiltiple-tabs)
// ---------------------------------------------------------------------------------------------------------------

const MtMenu = <template>
  <IonMenu @contentId="main" @menuId="first">
    <IonContent>
      <IonList>
        <IonMenuToggle @autoHide={{false}}>
          <IonItem
            @routerLink="/multiple-tabs"
            @routerDirection="none"
            @lines="none"
            @detail={{false}}
          >
            <IonLabel>Tab 1</IonLabel>
          </IonItem>
        </IonMenuToggle>
        <IonMenuToggle @autoHide={{false}}>
          <IonItem
            @routerLink="/multiple-tabs/tab2"
            @routerDirection="none"
            @lines="none"
            @detail={{false}}
          >
            <IonLabel>Tab 2</IonLabel>
          </IonItem>
        </IonMenuToggle>
      </IonList>
    </IonContent>
  </IonMenu>
</template>;

const MultipleTabs = <template>
  <IonPage data-pageid="multiple-tabs">
    <IonSplitPane @contentId="main">
      <MtMenu />
      <IonRouterOutlet id="main" />
    </IonSplitPane>
  </IonPage>
</template>;

const MtTab1 = <template>
  <IonTabs>
    <IonTabBar slot="bottom">
      <IonTabButton @tab="pagea" @href="/multiple-tabs/tab1/pagea"><IonLabel
        >Page A</IonLabel></IonTabButton>
      <IonTabButton @tab="pageb" @href="/multiple-tabs/tab1/pageb"><IonLabel
        >Page B</IonLabel></IonTabButton>
    </IonTabBar>
    <IonRouterOutlet id="tab1" />
  </IonTabs>
</template>;

const MtTab2 = <template>
  <IonTabs>
    <IonTabBar slot="bottom">
      <IonTabButton @tab="pagec" @href="/multiple-tabs/tab2/pagec"><IonLabel
        >Page C</IonLabel></IonTabButton>
      <IonTabButton @tab="paged" @href="/multiple-tabs/tab2/paged"><IonLabel
        >Page D</IonLabel></IonTabButton>
    </IonTabBar>
    <IonRouterOutlet id="tab2" />
  </IonTabs>
</template>;

const MtPage: TOC<{ Args: { name: string } }> = <template>
  <IonPage data-pageid={{@name}}>
    <IonHeader>
      <IonToolbar>
        <IonButtons><IonMenuButton /><IonTitle>{{@name}}</IonTitle></IonButtons>
      </IonToolbar>
    </IonHeader>
    <IonContent>{{@name}}</IonContent>
  </IonPage>
</template>;

export const multipleTabs: Feature = {
  map() {
    this.route('multiple-tabs', function () {
      this.route('tab1', function () {
        this.route('pagea');
        this.route('pageb');
      });
      this.route('tab2', function () {
        this.route('pagec');
        this.route('paged');
      });
    });
  },
  registrations: {
    'template:multiple-tabs': MultipleTabs,
    'route:multiple-tabs.index': redirectTo('multiple-tabs.tab1'),
    'template:multiple-tabs/tab1': MtTab1,
    'route:multiple-tabs.tab1.index': redirectTo('multiple-tabs.tab1.pagea'),
    'template:multiple-tabs/tab1/pagea': <template>
      <MtPage @name="PageA" />
    </template>,
    'template:multiple-tabs/tab1/pageb': <template>
      <MtPage @name="PageB" />
    </template>,
    'template:multiple-tabs/tab2': MtTab2,
    'route:multiple-tabs.tab2.index': redirectTo('multiple-tabs.tab2.pagec'),
    'template:multiple-tabs/tab2/pagec': <template>
      <MtPage @name="PageC" />
    </template>,
    'template:multiple-tabs/tab2/paged': <template>
      <MtPage @name="PageD" />
    </template>,
  },
};
