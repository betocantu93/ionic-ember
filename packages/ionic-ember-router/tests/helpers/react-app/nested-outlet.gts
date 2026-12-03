/** `react-router/test/base/src/pages/nested-outlet`: NestedOutlet and NestedOutlet2. */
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
} from 'ionic-ember';
import type { TOC } from '@ember/component/template-only';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { ParamsRoute, redirectTo } from '../routes.ts';
import type { Feature } from './index.gts';

/** `NestedOutlet` and `NestedOutlet2` are a bare `IonRouterOutlet` rendered by the root outlet. */
const BareOutlet = <template><IonRouterOutlet /></template>;

// ---------------------------------------------------------------------------------------------------------------
// nested-outlet
// ---------------------------------------------------------------------------------------------------------------

const FirstPage = <template>
  <IonPage data-pageid="firstpage">
    <IonHeader><IonToolbar><IonTitle
        >FirstPage</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonButton
        @routerLink="/nested-outlet/secondpage/page"
        @routerDirection="forward"
      >Go to second page</IonButton>
    </IonContent>
  </IonPage>
</template>;

const SecondPage = <template><IonRouterOutlet @ionPage={{true}} /></template>;

const Page = <template>
  <IonPage data-pageid="secondpage">
    <IonHeader><IonToolbar><IonTitle>Second Page</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonButton @routerLink="/nested-outlet" @routerDirection="root">Back with
        direction "root"</IonButton>
      <IonButton @routerLink="/nested-outlet" @routerDirection="back">Back with
        direction "back"</IonButton>
    </IonContent>
  </IonPage>
</template>;

export const nestedOutlet: Feature = {
  map() {
    this.route('nested-outlet', function () {
      this.route('secondpage', function () {
        this.route('page');
      });
    });
  },
  registrations: {
    'template:nested-outlet': BareOutlet,
    'template:nested-outlet.index': FirstPage,
    'template:nested-outlet.secondpage': SecondPage,
    'route:nested-outlet.secondpage.index': redirectTo(
      'nested-outlet.secondpage.page',
    ),
    'template:nested-outlet.secondpage.page': Page,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// nested-outlet2
// ---------------------------------------------------------------------------------------------------------------

const ListPage = <template>
  <IonRouterOutlet @ionPage={{true}} id="listpage" />
</template>;
const HomePage = <template>
  <IonRouterOutlet @ionPage={{true}} id="homepage" />
</template>;

const List = <template>
  <IonPage data-pageid="list">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton
            @defaultHref="/nested-outlet2/home"
            @text="Home"
          /></IonButtons>
        <IonTitle>List</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <IonList>
        <IonItem @detail={{true}} @routerLink="/nested-outlet2/list/1">Item #1</IonItem>
        <IonItem @detail={{true}} @routerLink="/nested-outlet2/list/2">Item #2</IonItem>
        <IonItem @detail={{true}} @routerLink="/nested-outlet2/list/3">Item #3</IonItem>
      </IonList>
    </IonContent>
  </IonPage>
</template>;

const Item: TOC<{ Args: { model: { id: string } } }> = <template>
  <IonPage data-pageid="item">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Item</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>Detail of item #{{@model.id}}</IonContent>
  </IonPage>
</template>;

const Welcome = <template>
  <IonPage data-pageid="welcome">
    <IonHeader><IonToolbar><IonTitle>Welcome</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonList>
        <IonItem @routerLink="/nested-outlet2/list" @detail={{true}}><IonLabel
          >Go to list from Welcome</IonLabel></IonItem>
        <IonItem @routerLink="/nested-outlet2/list/1" @detail={{true}}><IonLabel
          >Go to first item</IonLabel></IonItem>
      </IonList>
    </IonContent>
  </IonPage>
</template>;

const Home = <template>
  <IonPage data-pageid="home">
    <IonHeader><IonToolbar><IonTitle>Home</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonList>
        <IonItem
          @routerLink="/nested-outlet2/home/welcome"
          @target="_blank"
          @detail={{true}}
        ><IonLabel>Go to Welcome</IonLabel></IonItem>
        <IonItem @routerLink="/nested-outlet2/list" @detail={{true}}><IonLabel
          >Go to list from Home</IonLabel></IonItem>
      </IonList>
    </IonContent>
  </IonPage>
</template>;

export const nestedOutlet2: Feature = {
  map() {
    this.route('nested-outlet2', function () {
      this.route('list', function () {
        this.route('item', { path: ':id' });
      });
      this.route('home', function () {
        this.route('welcome');
      });
    });
  },
  registrations: {
    'template:nested-outlet2': BareOutlet,
    'route:nested-outlet2.index': redirectTo('nested-outlet2.home'),
    'template:nested-outlet2.list': ListPage,
    'template:nested-outlet2.list.index': List,
    'route:nested-outlet2.list.item': ParamsRoute,
    'template:nested-outlet2.list.item': Item,
    'template:nested-outlet2.home': HomePage,
    'template:nested-outlet2.home.index': Home,
    'template:nested-outlet2.home.welcome': Welcome,
  },
};
