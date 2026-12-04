import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import type { OverlayEventDetail, ToastButton } from '@ionic/core/components';
import {
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
  IonSegment,
  IonSegmentButton,
  IonToast,
  useIonToast,
} from 'ionic-ember';
import { checkmarkCircleOutline } from 'ionicons/icons';
import type OverlayLogService from '../services/overlay-log.ts';

type Position = 'top' | 'middle' | 'bottom';

/** IonToast inline and from code (`useIonToast`): position, buttons, duration. */
export default class ToastsSection extends Component {
  @service('overlay-log') declare log: OverlayLogService;

  @tracked open = false;
  @tracked position: Position = 'bottom';

  toast = useIonToast(this);

  buttons: ToastButton[] = [
    { text: 'Undo', role: 'undo', handler: () => this.log.add('IonToast Undo handler', 'undo') },
    { text: 'Close', role: 'cancel' },
  ];

  /** Bottom toasts sit above the page's log footer instead of covering it. */
  get anchor(): string | undefined {
    return this.position === 'bottom' ? 'overlay-log-footer' : undefined;
  }

  setPosition = (value: unknown) => {
    if (value === 'top' || value === 'middle' || value === 'bottom') this.position = value;
  };

  show = () => (this.open = true);

  dismissed = (event: CustomEvent<OverlayEventDetail>) => {
    this.open = false;
    this.log.dismissed('IonToast', event);
  };

  triggerDismissed = (event: CustomEvent<OverlayEventDetail>) => this.log.dismissed('IonToast @trigger', event);

  presentHook = () =>
    this.toast.present({
      message: 'Draft saved',
      icon: checkmarkCircleOutline,
      color: 'success',
      duration: 1500,
      position: this.position,
      positionAnchor: this.anchor,
      onDidDismiss: (event) => this.log.dismissed('useIonToast', event),
    });

  <template>
    <IonList @inset={{true}} id="toasts">
      <IonListHeader><IonLabel>IonToast</IonLabel></IonListHeader>
      <IonItem>
        <IonSegment @value={{this.position}} @onUpdate={{this.setPosition}} id="toast-position">
          <IonSegmentButton @value="top"><IonLabel>Top</IonLabel></IonSegmentButton>
          <IonSegmentButton @value="middle"><IonLabel>Middle</IonLabel></IonSegmentButton>
          <IonSegmentButton @value="bottom"><IonLabel>Bottom</IonLabel></IonSegmentButton>
        </IonSegment>
      </IonItem>
      <IonItem @button={{true}} @detail={{false}} id="toast-inline" {{on "click" this.show}}>
        <IonLabel><h2>Inline with buttons</h2><p>@isOpen · @duration 3000 · Undo / Close</p></IonLabel>
      </IonItem>
      <IonItem @button={{true}} @detail={{false}} id="toast-trigger">
        <IonLabel><h2>Opened by @trigger</h2><p>@duration 2000 · role "timeout"</p></IonLabel>
      </IonItem>
      <IonItem @button={{true}} @detail={{false}} id="toast-hook" {{on "click" this.presentHook}}>
        <IonLabel><h2>useIonToast(this)</h2><p>present(options) · icon, color, 1.5 s</p></IonLabel>
      </IonItem>
    </IonList>

    <IonToast
      @isOpen={{this.open}}
      @message="Message archived"
      @duration={{3000}}
      @position={{this.position}}
      @positionAnchor={{this.anchor}}
      @buttons={{this.buttons}}
      @onDidDismiss={{this.dismissed}}
    />
    <IonToast
      @trigger="toast-trigger"
      @message="Opened by a trigger"
      @duration={{2000}}
      @position={{this.position}}
      @positionAnchor={{this.anchor}}
      @onDidDismiss={{this.triggerDismissed}}
    />
  </template>
}
