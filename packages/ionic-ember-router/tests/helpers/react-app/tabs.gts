/** `react-router/test/base/src/pages/tabs/{Tabs,TabsSecondary}.tsx`. */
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
  IonTabs,
  IonTabBar,
  IonTabButton,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { redirectTo } from '../routes.ts';
import type { Feature } from './index.gts';

const Tabs = <template>
  <IonTabs data-pageid="tabs">
    <IonRouterOutlet id="tabs" />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="tab1" @href="/tabs/tab1"><IonLabel
        >Tab1</IonLabel></IonTabButton>
      <IonTabButton @tab="tab2" @href="/tabs/tab2"><IonLabel
        >Tab2</IonLabel></IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>;

const Tab1 = <template>
  <IonPage data-pageid="tab1">
    <IonHeader><IonToolbar><IonTitle>Tab1</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonButton @routerLink="/tabs/tab1/child" id="child-one">Go to Tab1Child1</IonButton>
      <IonButton @routerLink="/tabs-secondary/tab1" id="tabs-secondary">Go to
        Secondary Tabs</IonButton>
    </IonContent>
  </IonPage>
</template>;

const Tab1Child1 = <template>
  <IonPage data-pageid="tab1child1">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton
            @defaultHref="/tabs/tab1"
          /></IonButtons>
        <IonTitle>Tab1</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      Tab 1 Child 1
      <IonButton @routerLink="/tabs/tab1/child2" id="child-two">Go to Tab1Child2</IonButton>
    </IonContent>
  </IonPage>
</template>;

const Tab1Child2 = <template>
  <IonPage data-pageid="tab1child2">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Tab1</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>Tab 1 Child 2</IonContent>
  </IonPage>
</template>;

const Tab2 = <template>
  <IonPage data-pageid="tab2">
    <IonHeader><IonToolbar><IonTitle>Tab2</IonTitle></IonToolbar></IonHeader>
    <IonContent>Tab 2</IonContent>
  </IonPage>
</template>;

const TabsSecondary = <template>
  <IonTabs>
    <IonRouterOutlet id="tabs-secondary" />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="tab1-secondary" @href="/tabs-secondary/tab1"><IonLabel
        >Tab1</IonLabel></IonTabButton>
      <IonTabButton @tab="tab2-secondary" @href="/tabs-secondary/tab2"><IonLabel
        >Tab2</IonLabel></IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>;

const Tab1Secondary = <template>
  <IonPage data-pageid="tab1-secondary">
    <IonHeader>
      <IonToolbar>
        <IonTitle>Tab1</IonTitle>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
      </IonToolbar>
    </IonHeader>
    <IonContent>Tab 1</IonContent>
  </IonPage>
</template>;

const Tab2Secondary = <template>
  <IonPage data-pageid="tab2-secondary">
    <IonHeader><IonToolbar><IonTitle>Tab2</IonTitle></IonToolbar></IonHeader>
    <IonContent>Tab 2</IonContent>
  </IonPage>
</template>;

export const tabs: Feature = {
  map() {
    this.route('tabs', function () {
      this.route('tab1');
      this.route('tab2');
      this.route('tab1-child', { path: 'tab1/child' });
      this.route('tab1-child2', { path: 'tab1/child2' });
    });
    this.route('tabs-secondary', function () {
      this.route('tab1');
      this.route('tab2');
    });
  },
  registrations: {
    'template:tabs': Tabs,
    'route:tabs.index': redirectTo('tabs.tab1'),
    'template:tabs/tab1': Tab1,
    'template:tabs/tab2': Tab2,
    'template:tabs/tab1-child': Tab1Child1,
    'template:tabs/tab1-child2': Tab1Child2,
    'template:tabs-secondary': TabsSecondary,
    'route:tabs-secondary.index': redirectTo('tabs-secondary.tab1'),
    'template:tabs-secondary/tab1': Tab1Secondary,
    'template:tabs-secondary/tab2': Tab2Secondary,
  },
};
