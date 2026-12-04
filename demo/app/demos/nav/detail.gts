import Component from '@glimmer/component';
import { fn } from '@ember/helper';
import {
  IonHeader,
  IonToolbar,
  IonButtons,
  IonBackButton,
  IonTitle,
  IonContent,
  IonButton,
  IonNote,
  onIonViewWillEnter,
  onIonViewDidEnter,
  onIonViewWillLeave,
  onIonViewDidLeave,
} from 'ionic-ember';
import { PLANETS } from './log.ts';
import type { NavLog, Planet } from './log.ts';

export interface NavDetailSignature {
  Args: { planet: Planet; log: NavLog };
}

/** A page pushed on the `IonNav`: its args are the `componentProps` it was pushed with. */
export default class NavDetail extends Component<NavDetailSignature> {
  get next(): Planet | undefined {
    return PLANETS.find((planet) => planet.id === this.args.planet.id + 1);
  }

  nav(event: Event): HTMLIonNavElement {
    return (event.target as HTMLElement).closest('ion-nav')!;
  }

  pushNext = (event: Event) => {
    const { next } = this;
    if (next)
      void this.nav(event).push(NavDetail, {
        planet: next,
        log: this.args.log,
      });
  };

  popToRoot = (event: Event) => void this.nav(event).popToRoot();

  <template>
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>{{@planet.name}}</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent
      class="ion-padding"
      data-nav-page={{@planet.name}}
      {{onIonViewWillEnter (fn @log.add @planet.name "willEnter")}}
      {{onIonViewDidEnter (fn @log.add @planet.name "didEnter")}}
      {{onIonViewWillLeave (fn @log.add @planet.name "willLeave")}}
      {{onIonViewDidLeave (fn @log.add @planet.name "didLeave")}}
    >
      <h2>{{@planet.name}}</h2>
      <p>{{@planet.note}}</p>
      <IonNote>{{@planet.moons}} moons</IonNote>
      {{#if this.next}}
        <IonButton
          expand="block"
          class="nav-push-next"
          @onClick={{this.pushNext}}
        >Push {{this.next.name}}</IonButton>
      {{/if}}
      <IonButton
        expand="block"
        fill="outline"
        class="nav-pop-root"
        @onClick={{this.popToRoot}}
      >Pop to root</IonButton>
    </IonContent>
  </template>
}
