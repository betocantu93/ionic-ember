import Component from '@glimmer/component';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import type { IonRouterService } from 'ionic-ember-router';
import {
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonButton,
  IonContent,
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
  IonNote,
} from 'ionic-ember';
import type OverlayLogService from '../services/overlay-log.ts';

export interface Trip {
  from: string;
  to: string;
  seats: string[];
}

export interface TripDetailsSignature {
  Args: {
    trip: Trip;
    /** Closes the modal; `useIonModal`'s `dismiss`, passed in by the page. */
    onClose: (data?: unknown, role?: string) => Promise<void>;
  };
}

/**
 * Contents of the `useIonModal` example. `useIonModal(this, ...)` renders it with the page's owner, so it injects the
 * app's services like any other component: the demo's log and `service:ion-router`.
 */
export default class TripDetails extends Component<TripDetailsSignature> {
  @service('overlay-log') declare log: OverlayLogService;
  @service('ion-router') declare ionRouter: IonRouterService;

  choose = (seat: string) => void this.args.onClose({ seat }, 'confirm');
  cancel = () => void this.args.onClose(undefined, 'cancel');
  note = () => this.log.add('TripDetails', 'from inside the modal', { seats: this.args.trip.seats.length });

  /** Close first, then navigate: a modal is not part of the page stack and would stay open over the next page. */
  openNavigation = async () => {
    await this.args.onClose(undefined, 'navigate');
    this.ionRouter.push('/navigation');
  };

  <template>
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonButton id="trip-cancel" {{on "click" this.cancel}}>Cancel</IonButton></IonButtons>
        <IonTitle>{{@trip.from}} → {{@trip.to}}</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent class="grouped">
      <IonList @inset={{true}}>
        <IonListHeader><IonLabel>componentProps</IonLabel></IonListHeader>
        {{#each @trip.seats as |seat|}}
          <IonItem @button={{true}} @detail={{true}} class="trip-seat" {{on "click" (fn this.choose seat)}}>
            <IonLabel>Seat {{seat}}</IonLabel>
          </IonItem>
        {{/each}}
      </IonList>
      <IonList @inset={{true}}>
        <IonListHeader><IonLabel>Injected services</IonLabel></IonListHeader>
        <IonItem>
          <IonLabel>service:overlay-log</IonLabel>
          <IonNote slot="end" id="trip-log-count">{{this.log.entries.length}} entries</IonNote>
        </IonItem>
        <IonItem @button={{true}} @detail={{false}} id="trip-log" {{on "click" this.note}}>
          <IonLabel color="primary">Write to the log from here</IonLabel>
        </IonItem>
        <IonItem @button={{true}} @detail={{true}} id="trip-navigate" {{on "click" this.openNavigation}}>
          <IonLabel>
            <h2>Close, then ionRouter.push('/navigation')</h2>
            <p>service:ion-router</p>
          </IonLabel>
        </IonItem>
      </IonList>
    </IonContent>
  </template>
}
