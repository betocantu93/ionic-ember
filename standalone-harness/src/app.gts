import Component from '@glimmer/component';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import {
  IonApp, IonPage, IonHeader, IonToolbar, IonTitle, IonContent, IonList, IonItem, IonLabel,
  IonToggle, IonInput, IonButton, IonBadge,
} from 'ionic-ember';
import type Session from './session.ts';
import { useIonModal } from 'ionic-ember';
import DetailsModal from './details-modal.gts';

export default class App extends Component<{ Args: { title: string; onDestroy: () => void } }> {
  @service declare session: Session;

  modal = useIonModal(this, DetailsModal, () => ({
    note: 'Abierto con useIonModal',
    dismiss: () => void this.modal.dismiss(),
  }));

  openModal = () => void this.modal.present();

  setUser = (value: string | number | null | undefined) => (this.session.user = String(value ?? ''));
  setNotifications = (value: boolean | undefined) => (this.session.notifications = Boolean(value));

  <template>
    <IonApp>
      <IonPage>
        <IonHeader>
          <IonToolbar color="primary"><IonTitle data-test-title>{{@title}}</IonTitle></IonToolbar>
        </IonHeader>
        <IonContent class="ion-padding">
          <IonList>
            <IonItem>
              <IonInput data-test-user @label="Usuario" @value={{this.session.user}} @onUpdate={{this.setUser}} />
            </IonItem>
            <IonItem>
              <IonToggle data-test-toggle @checked={{this.session.notifications}} @onUpdate={{this.setNotifications}}>
                Notificaciones
              </IonToggle>
            </IonItem>
            <IonItem>
              <IonLabel data-test-greeting>Hola {{this.session.user}}</IonLabel>
              <IonBadge data-test-state slot="end">{{if this.session.notifications "on" "off"}}</IonBadge>
            </IonItem>
          </IonList>
          <IonButton data-test-open-modal @expand="block" {{on "click" this.openModal}}>Detalles</IonButton>
          <IonButton data-test-destroy @expand="block" {{on "click" @onDestroy}}>Desmontar</IonButton>
        </IonContent>
      </IonPage>
    </IonApp>
  </template>
}
