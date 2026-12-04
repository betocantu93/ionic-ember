import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import type { AlertButton, AlertInput, OverlayEventDetail } from '@ionic/core/components';
import { IonList, IonListHeader, IonItem, IonLabel, IonAlert, useIonAlert } from 'ionic-ember';
import type OverlayLogService from '../services/overlay-log.ts';

type DismissEvent = CustomEvent<OverlayEventDetail>;

/** IonAlert inline (`@isOpen`, `@trigger`) and from code (`useIonAlert`). */
export default class AlertsSection extends Component {
  @service('overlay-log') declare log: OverlayLogService;

  @tracked confirmOpen = false;
  @tracked inputsOpen = false;

  alert = useIonAlert(this);

  confirmButtons: AlertButton[] = [
    { text: 'Cancel', role: 'cancel' },
    {
      text: 'Delete',
      role: 'destructive',
      // A handler runs before the alert closes; returning `false` would keep it open.
      handler: () => this.log.add('IonAlert Delete handler', 'destructive', 'runs before the alert closes'),
    },
  ];

  inputs: AlertInput[] = [
    { name: 'name', placeholder: 'Name', attributes: { autocapitalize: 'words' } },
    { name: 'email', type: 'email', placeholder: 'Email' },
  ];

  inputButtons: AlertButton[] = [
    { text: 'Cancel', role: 'cancel' },
    { text: 'Invite', role: 'confirm' },
  ];

  okButtons: AlertButton[] = [{ text: 'OK', role: 'confirm' }];

  openConfirm = () => (this.confirmOpen = true);
  openInputs = () => (this.inputsOpen = true);

  // `@isOpen` is a one-way arg: the alert closes itself, so put the state back on `@onDidDismiss`.
  confirmDismissed = (event: DismissEvent) => {
    this.confirmOpen = false;
    this.log.dismissed('IonAlert', event);
  };

  inputsDismissed = (event: DismissEvent) => {
    this.inputsOpen = false;
    this.log.dismissed('IonAlert inputs', event);
  };

  triggerDismissed = (event: DismissEvent) => this.log.dismissed('IonAlert @trigger', event);

  presentHook = () =>
    this.alert.present({
      header: 'Notifications',
      message: 'Pick how often you want a summary.',
      inputs: [
        { type: 'radio', label: 'Every day', value: 'daily', checked: true },
        { type: 'radio', label: 'Every week', value: 'weekly' },
        { type: 'radio', label: 'Never', value: 'never' },
      ],
      buttons: [
        { text: 'Cancel', role: 'cancel' },
        { text: 'Save', role: 'confirm' },
      ],
      onDidDismiss: (event) => this.log.dismissed('useIonAlert', event),
    });

  // The short form takes no callbacks: a button handler reports the choice.
  presentShort = () =>
    this.alert.present('Saved to your library.', [
      { text: 'Ok', role: 'confirm', handler: () => this.log.add('useIonAlert short form handler', 'confirm') },
    ]);

  <template>
    <IonList @inset={{true}} id="alerts">
      <IonListHeader><IonLabel>IonAlert</IonLabel></IonListHeader>
      <IonItem @button={{true}} @detail={{false}} id="alert-confirm" {{on "click" this.openConfirm}}>
        <IonLabel><h2>Confirm with handlers</h2><p>@isOpen · Cancel / Delete roles</p></IonLabel>
      </IonItem>
      <IonItem @button={{true}} @detail={{false}} id="alert-inputs" {{on "click" this.openInputs}}>
        <IonLabel><h2>Inputs</h2><p>data.values comes back on dismiss</p></IonLabel>
      </IonItem>
      <IonItem @button={{true}} @detail={{false}} id="alert-trigger">
        <IonLabel><h2>Opened by @trigger</h2><p>no state: the alert listens for clicks on #alert-trigger</p></IonLabel>
      </IonItem>
      <IonItem @button={{true}} @detail={{false}} id="alert-hook" {{on "click" this.presentHook}}>
        <IonLabel><h2>useIonAlert(this)</h2><p>present(options) with radio inputs</p></IonLabel>
      </IonItem>
      <IonItem @button={{true}} @detail={{false}} id="alert-hook-short" {{on "click" this.presentShort}}>
        <IonLabel><h2>useIonAlert short form</h2><p>present(message, buttons) · a button handler logs</p></IonLabel>
      </IonItem>
    </IonList>

    <IonAlert
      @isOpen={{this.confirmOpen}}
      @header="Delete this photo?"
      @message="It is removed from all your devices."
      @buttons={{this.confirmButtons}}
      @onDidDismiss={{this.confirmDismissed}}
    />
    <IonAlert
      @isOpen={{this.inputsOpen}}
      @header="Invite a friend"
      @inputs={{this.inputs}}
      @buttons={{this.inputButtons}}
      @onDidDismiss={{this.inputsDismissed}}
    />
    <IonAlert
      @trigger="alert-trigger"
      @header="Opened by a trigger"
      @message="@trigger takes the id of the element to listen to."
      @buttons={{this.okButtons}}
      @onDidDismiss={{this.triggerDismissed}}
    />
  </template>
}
