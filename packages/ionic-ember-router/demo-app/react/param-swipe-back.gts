/** `react-router/test/base/src/pages/param-swipe-back/ParamSwipeBack.tsx` (issue 27900). */
import {
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonBackButton,
  IonItem,
} from 'ionic-ember';
import type { TOC } from '@ember/component/template-only';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { ParamsRoute } from '../../tests/helpers/routes.ts';
import { NavigateButton } from '../../tests/helpers/react-app/nav.gts';
import type { Feature } from './feature.ts';

type Named = TOC<{ Args: { model: { name: string } } }>;

// --- Reproduction A: /user/alex -> /middle -> /user/sean -> back -> back ---

const Start = <template>
  <IonPage data-pageid="psb-start">
    <IonHeader><IonToolbar><IonTitle>Param Swipe Back</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonItem @routerLink="/param-swipe-back/user/alex" id="go-to-alex">Go to
        User Alex</IonItem>
      <IonItem @routerLink="/param-swipe-back/user/sean" id="go-to-sean">Go to
        User Sean</IonItem>
      <IonItem @routerLink="/param-swipe-back/middle" id="go-to-middle">Go to
        Middle</IonItem>
    </IonContent>
  </IonPage>
</template>;

const UserPage: Named = <template>
  <IonPage data-pageid="psb-user-{{@model.name}}">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>User {{@model.name}}</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <div>User: {{@model.name}}</div>
      <IonItem @routerLink="/param-swipe-back/middle" id="go-to-middle">Go to
        Middle</IonItem>
      <IonItem @routerLink="/param-swipe-back/user/alex" id="go-to-alex">Go to
        User Alex</IonItem>
      <IonItem @routerLink="/param-swipe-back/user/sean" id="go-to-sean">Go to
        User Sean</IonItem>
    </IonContent>
  </IonPage>
</template>;

const MiddlePage = <template>
  <IonPage data-pageid="psb-middle">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Middle Page</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <div>Middle Page</div>
      <IonItem @routerLink="/param-swipe-back/user/alex" id="go-to-alex">Go to
        User Alex</IonItem>
      <IonItem @routerLink="/param-swipe-back/user/sean" id="go-to-sean">Go to
        User Sean</IonItem>
    </IonContent>
  </IonPage>
</template>;

// --- Reproduction B: /item/one -> replace /item/two -> /item/two/details -> back ---

const ItemPage: Named = <template>
  <IonPage data-pageid="psb-item-{{@model.name}}">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Item {{@model.name}}</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <div>Item: {{@model.name}}</div>
      <NavigateButton
        id="replace-with-two"
        @to="/param-swipe-back-b/item/two"
        @replace={{true}}
      >Replace with /item/two</NavigateButton>
      <IonItem
        @routerLink="/param-swipe-back-b/item/{{@model.name}}/details"
        id="go-to-details"
      >Go to Details</IonItem>
    </IonContent>
  </IonPage>
</template>;

const ItemDetails: Named = <template>
  <IonPage data-pageid="psb-item-{{@model.name}}-details">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Details for {{@model.name}}</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <div>Details for item: {{@model.name}}</div>
    </IonContent>
  </IonPage>
</template>;

export const paramSwipeBack: Feature = {
  map() {
    this.route('param-swipe-back', function () {
      this.route('user', { path: 'user/:name' });
      this.route('middle');
    });
    this.route('param-swipe-back-b', function () {
      this.route('item', { path: 'item/:name' });
      this.route('item-details', { path: 'item/:name/details' });
    });
  },
  registrations: {
    'template:param-swipe-back': <template>
      <IonRouterOutlet id="param-swipe-back" />
    </template>,
    'template:param-swipe-back.index': Start,
    'route:param-swipe-back.user': ParamsRoute,
    'template:param-swipe-back.user': UserPage,
    'template:param-swipe-back.middle': MiddlePage,
    'template:param-swipe-back-b': <template>
      <IonRouterOutlet id="param-swipe-back-b" />
    </template>,
    'route:param-swipe-back-b.item': ParamsRoute,
    'template:param-swipe-back-b.item': ItemPage,
    'route:param-swipe-back-b.item-details': ParamsRoute,
    'template:param-swipe-back-b.item-details': ItemDetails,
  },
};
