/** `react-router/test/base/src/pages/swipe-to-go-back/SwipeToGoBack.tsx` and `pages/params/Params.tsx`. */
import {
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonButton,
  IonBackButton,
  IonItem,
} from 'ionic-ember';
import type { TOC } from '@ember/component/template-only';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { ParamsRoute } from '../../tests/helpers/routes.ts';
import type { Feature } from './feature.ts';

const Main = <template>
  <IonPage data-pageid="main">
    <IonHeader><IonToolbar><IonTitle>Main</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonItem @routerLink="/swipe-to-go-back/details">Details</IonItem>
    </IonContent>
  </IonPage>
</template>;

const Details = <template>
  <IonPage data-pageid="details">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Details</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <div>Details</div>
      <IonItem
        @routerLink="/swipe-to-go-back/details2"
        id="go-to-details2"
      >Details 2</IonItem>
    </IonContent>
  </IonPage>
</template>;

const Details2 = <template>
  <IonPage data-pageid="details2">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Details 2</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <div>Details 2</div>
    </IonContent>
  </IonPage>
</template>;

const DisabledMain = <template>
  <IonPage data-pageid="disabled-main">
    <IonHeader><IonToolbar><IonTitle>Disabled Main</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonItem
        @routerLink="/swipe-to-go-back-disabled/details"
      >Details</IonItem>
    </IonContent>
  </IonPage>
</template>;

const DisabledDetails = <template>
  <IonPage data-pageid="disabled-details">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Disabled Details</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <div>Details (swipe disabled)</div>
    </IonContent>
  </IonPage>
</template>;

export const swipeToGoBack: Feature = {
  map() {
    this.route('swipe-to-go-back', function () {
      this.route('details');
      this.route('details2');
    });
    this.route('swipe-to-go-back-disabled', function () {
      this.route('details');
    });
  },
  registrations: {
    'template:swipe-to-go-back': <template>
      <IonRouterOutlet id="swipe-to-go-back" />
    </template>,
    'template:swipe-to-go-back.index': Main,
    'template:swipe-to-go-back.details': Details,
    'template:swipe-to-go-back.details2': Details2,
    'template:swipe-to-go-back-disabled': <template>
      <IonRouterOutlet id="swipe-to-go-back-disabled" @swipeGesture={{false}} />
    </template>,
    'template:swipe-to-go-back-disabled.index': DisabledMain,
    'template:swipe-to-go-back-disabled.details': DisabledDetails,
  },
};

const nextParam = (id: string) => {
  const n = parseInt(id);
  return isNaN(n) ? '/params/1' : `/params/${n + 1}`;
};

const Params: TOC<{ Args: { model: { id: string } } }> = <template>
  <IonPage data-pageid="params-{{@model.id}}">
    <IonHeader>
      <IonToolbar>
        <IonTitle>Params {{@model.id}}</IonTitle>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <IonButton id="next-page" @routerLink={{nextParam @model.id}}>Go to next
        param</IonButton>
      <br />
      Page ID:
      {{@model.id}}
    </IonContent>
  </IonPage>
</template>;

export const params: Feature = {
  map() {
    this.route('params', { path: '/params/:id' });
  },
  registrations: {
    'route:params': ParamsRoute,
    'template:params': Params,
  },
};
