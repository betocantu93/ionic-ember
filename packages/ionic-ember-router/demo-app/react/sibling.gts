/**
 * `react-router/test/base/src/pages/replace-sibling/ReplaceSibling.tsx` (issue 31815: the pages the swipe test
 * uses) and `pages/splat-sibling/SplatSibling.tsx` (issue 31477).
 */
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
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
  IonLabel,
  IonList,
} from 'ionic-ember';
import type { TOC } from '@ember/component/template-only';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import type IonRouterService from '#src/services/ion-router.ts';
import { ParamsRoute } from '../../tests/helpers/routes.ts';
import type { Feature } from './feature.ts';

// ---------------------------------------------------------------------------------------------------------------
// replace-sibling: flat routes of the root outlet
// ---------------------------------------------------------------------------------------------------------------

let homeMounts = 0;

class ReplaceSiblingHome extends Component {
  /** React: `useState(() => ++homeMounts)`, so a remount shows a new number. */
  mount = ++homeMounts;
  @tracked count = 0;
  increment = () => this.count++;

  <template>
    <IonPage data-pageid="replace-sibling-home">
      <IonHeader><IonToolbar><IonTitle>Home</IonTitle></IonToolbar></IonHeader>
      <IonContent>
        <div data-testid="home-mount">{{this.mount}}</div>
        <div data-testid="home-count">{{this.count}}</div>
        <IonButton data-testid="increment" {{on "click" this.increment}}>
          Increment
        </IonButton>
        <IonButton data-testid="open-new" @routerLink="/replace-sibling/new">
          New item
        </IonButton>
        <IonButton
          data-testid="open-detail"
          @routerLink="/replace-sibling/detail"
        >
          Open detail
        </IonButton>
      </IonContent>
    </IonPage>
  </template>
}

const ReplaceSiblingDetail = <template>
  <IonPage data-pageid="replace-sibling-detail">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Detail</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <IonButton data-testid="open-new" @routerLink="/replace-sibling/new">
        New item
      </IonButton>
    </IonContent>
  </IonPage>
</template>;

class ReplaceSiblingNew extends Component {
  @service('ion-router') declare ionRouter: IonRouterService;
  save = () =>
    this.ionRouter.push('/replace-sibling/list', 'forward', 'replace');

  <template>
    <IonPage data-pageid="replace-sibling-new">
      <IonHeader>
        <IonToolbar>
          <IonButtons slot="start"><IonBackButton /></IonButtons>
          <IonTitle>New item</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent>
        <IonButton data-testid="save" {{on "click" this.save}}>
          Save
        </IonButton>
      </IonContent>
    </IonPage>
  </template>
}

const ReplaceSiblingList = <template>
  <IonPage data-pageid="replace-sibling-list">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>List</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <p>The item list.</p>
    </IonContent>
  </IonPage>
</template>;

export const replaceSibling: Feature = {
  map() {
    this.route('replace-sibling-home', { path: '/replace-sibling/home' });
    this.route('replace-sibling-detail', { path: '/replace-sibling/detail' });
    this.route('replace-sibling-new', { path: '/replace-sibling/new' });
    this.route('replace-sibling-list', { path: '/replace-sibling/list' });
  },
  registrations: {
    'template:replace-sibling-home': ReplaceSiblingHome,
    'template:replace-sibling-detail': ReplaceSiblingDetail,
    'template:replace-sibling-new': ReplaceSiblingNew,
    'template:replace-sibling-list': ReplaceSiblingList,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// splat-sibling
// ---------------------------------------------------------------------------------------------------------------

class SplatHome extends Component {
  @tracked count = 0;
  increment = () => this.count++;

  <template>
    <IonPage data-pageid="splat-sibling-home">
      <IonHeader><IonToolbar><IonTitle>Splat Home</IonTitle></IonToolbar></IonHeader>
      <IonContent>
        <IonButton data-testid="increment" {{on "click" this.increment}}>
          Increment
        </IonButton>
        <div data-testid="count">{{this.count}}</div>
        <IonList>
          <IonItem
            @detail={{true}}
            @routerLink="/splat-sibling/detail/12"
            data-testid="open-detail"
          >
            <IonLabel>Open item 12</IonLabel>
          </IonItem>
        </IonList>
      </IonContent>
    </IonPage>
  </template>
}

const SplatDetail: TOC<{ Args: { model: { id: string } } }> = <template>
  <IonPage data-pageid="splat-sibling-detail">
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton
            @defaultHref="/splat-sibling"
          /></IonButtons>
        <IonTitle>Detail</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <div data-testid="detail-id">{{@model.id}}</div>
    </IonContent>
  </IonPage>
</template>;

export const splatSibling: Feature = {
  map() {
    // React's `*` also matches the outlet's own path; Ember's `*path` needs a segment, so the index renders it too.
    this.route('splat-sibling', function () {
      this.route('detail', { path: 'detail/:id' });
      this.route('splat', { path: '*path' });
    });
  },
  registrations: {
    'template:splat-sibling': <template>
      <IonRouterOutlet id="splat-sibling-outlet" />
    </template>,
    'template:splat-sibling.index': SplatHome,
    'template:splat-sibling.splat': SplatHome,
    'route:splat-sibling.detail': ParamsRoute,
    'template:splat-sibling.detail': SplatDetail,
  },
};
