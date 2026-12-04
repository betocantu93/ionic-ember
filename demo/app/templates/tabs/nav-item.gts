import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import type { IonRouterService } from 'ionic-ember-router';
import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonButtons,
  IonBackButton,
  IonTitle,
  IonContent,
  IonButton,
  IonList,
  IonItem,
  IonLabel,
  IonNote,
  IonListHeader,
} from 'ionic-ember';

const next = (id: string) => String(Number(id) + 1);
const time = () => new Date().toLocaleTimeString();

interface Signature {
  Args: { model: { id: string } };
}

/** Pages of one route stack up, each with its own `@model`; the lifecycle log shows what each one went through. */
export default class NavItem extends Component<Signature> {
  @service declare ionRouter: IonRouterService;
  @tracked log: string[] = [];

  record = (name: string) => {
    this.log = [...this.log, `${time()} ${name}`];
  };
  willEnter = () => this.record('ionViewWillEnter');
  didEnter = () => this.record('ionViewDidEnter');
  willLeave = () => this.record('ionViewWillLeave');
  didLeave = () => this.record('ionViewDidLeave');

  get canGoBack() {
    return this.ionRouter.canGoBack();
  }

  goBack = () => this.ionRouter.goBack();

  <template>
    <IonPage
      class="nav-item"
      data-id={{@model.id}}
      @onIonViewWillEnter={{this.willEnter}}
      @onIonViewDidEnter={{this.didEnter}}
      @onIonViewWillLeave={{this.willLeave}}
      @onIonViewDidLeave={{this.didLeave}}
    >
      <IonHeader><IonToolbar>
          <IonButtons slot="start"><IonBackButton @defaultHref="/navigation" /></IonButtons>
          <IonTitle>Item {{@model.id}}</IonTitle>
        </IonToolbar></IonHeader>
      <IonContent class="ion-padding">
        <p>Each page of this stack is a view of the same route with its own
          <code>@model</code>. Swipe from the left edge (iOS) to go back.</p>
        <IonButton class="next" @routerLink="/navigation/item/{{next @model.id}}">Push item
          {{next @model.id}}</IonButton>
        <IonButton fill="outline" @routerLink="/navigation/item/{{next @model.id}}" @routerDirection="back">
          Item
          {{next @model.id}}
          with a back animation
        </IonButton>
        <IonButton fill="clear" {{on "click" this.goBack}}>goBack()</IonButton>
        <p class="demo-value">canGoBack(): {{if this.canGoBack "true" "false"}}</p>

        <IonList>
          <IonListHeader><IonLabel>Lifecycle of this page</IonLabel></IonListHeader>
          {{#each this.log as |entry|}}
            <IonItem><IonNote>{{entry}}</IonNote></IonItem>
          {{/each}}
        </IonList>
      </IonContent>
    </IonPage>
  </template>
}
