import Component from '@glimmer/component';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import type { IonRouterService } from 'ionic-ember-router';
import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonContent,
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
  IonNote,
} from 'ionic-ember';

/** Every way to move between pages: links, the `ion-router` service, a slow model hook, relative links. */
export default class NavigationPage extends Component {
  @service declare ionRouter: IonRouterService;

  go = (how: 'push' | 'replace' | 'root', event: Event) => {
    event.preventDefault();
    if (how === 'push') this.ionRouter.push('/navigation/item/1');
    else if (how === 'replace') this.ionRouter.replace('/navigation/item/1');
    else this.ionRouter.navigateRoot('/navigation/item/1');
  };

  <template>
    <IonPage>
      <IonHeader><IonToolbar><IonTitle>Navigation</IonTitle></IonToolbar></IonHeader>
      <IonContent class="grouped">
        <IonHeader @collapse="condense"><IonToolbar><IonTitle
              size="large"
            >Navigation</IonTitle></IonToolbar></IonHeader>

        <IonList @inset={{true}}>
          <IonListHeader><IonLabel>Links</IonLabel></IonListHeader>
          <IonItem @routerLink="/navigation/item/1" @detail={{true}} id="nav-push">
            <IonLabel><h2>Push a page</h2><p>@routerLink · back button and swipe back pop it</p></IonLabel>
          </IonItem>
          <IonItem @route="tabs.nav-item" @model="7" @detail={{true}} id="nav-route">
            <IonLabel><h2>Ember route + model</h2><p>@route="tabs.nav-item" @model="7"</p></IonLabel>
          </IonItem>
          <IonItem @routerLink="/navigation/item/1" @routerDirection="root" @detail={{true}}>
            <IonLabel><h2>Root direction</h2><p>@routerDirection="root" · no back button</p></IonLabel>
          </IonItem>
          <IonItem @routerLink="relative" @detail={{true}} id="nav-relative">
            <IonLabel><h2>Relative link</h2><p>@routerLink="relative" resolves like React Router's Link</p></IonLabel>
          </IonItem>
        </IonList>

        <IonList @inset={{true}}>
          <IonListHeader><IonLabel>Slow model hook</IonLabel></IonListHeader>
          <IonItem @routerLink="/navigation/slow/1" @detail={{true}} id="nav-slow">
            <IonLabel>
              <h2>Push before the data is there</h2>
              <p>The model takes 1.2 s: the loading page animates in at once</p>
            </IonLabel>
          </IonItem>
        </IonList>

        <IonList @inset={{true}}>
          <IonListHeader><IonLabel>From code: service:ion-router</IonLabel></IonListHeader>
          <IonItem @button={{true}} {{on "click" (fn this.go "push")}}>
            <IonLabel>push('/navigation/item/1')</IonLabel>
          </IonItem>
          <IonItem @button={{true}} {{on "click" (fn this.go "replace")}}>
            <IonLabel>replace('/navigation/item/1')</IonLabel>
          </IonItem>
          <IonItem @button={{true}} {{on "click" (fn this.go "root")}}>
            <IonLabel>navigateRoot('/navigation/item/1')</IonLabel>
          </IonItem>
        </IonList>

        <IonList @inset={{true}}>
          <IonListHeader><IonLabel>Tabs</IonLabel></IonListHeader>
          <IonItem>
            <IonLabel class="ion-text-wrap">
              <p>Each tab keeps its own stack: push a few pages, switch tabs and come back. Tapping the active tab pops
                to its root.</p>
            </IonLabel>
          </IonItem>
          <IonItem @routerLink="/components/buttons" @detail={{true}}>
            <IonLabel>Open a page in another tab</IonLabel>
            <IonNote slot="end">/components/buttons</IonNote>
          </IonItem>
        </IonList>
      </IonContent>
    </IonPage>
  </template>
}
