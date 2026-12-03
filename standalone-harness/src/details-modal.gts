import Component from '@glimmer/component';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { IonHeader, IonToolbar, IonTitle, IonContent, IonButton } from 'ionic-ember';
import type Session from './session.ts';

/** Rendered by useIonModal with the mount's owner: it injects the same session. */
export default class DetailsModal extends Component<{ Args: { note: string; dismiss: () => void } }> {
  @service declare session: Session;

  <template>
    <IonHeader><IonToolbar><IonTitle>Detalles</IonTitle></IonToolbar></IonHeader>
    <IonContent class="ion-padding">
      <p data-test-modal-body>{{@note}} — {{this.session.user}}</p>
      <IonButton data-test-modal-close {{on "click" @dismiss}}>Cerrar</IonButton>
    </IonContent>
  </template>
}
