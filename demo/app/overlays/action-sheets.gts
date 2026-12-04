import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import type { ActionSheetButton, OverlayEventDetail } from '@ionic/core/components';
import { IonList, IonListHeader, IonItem, IonLabel, IonActionSheet, useIonActionSheet } from 'ionic-ember';
import { shareOutline, heartOutline, trashOutline, close } from 'ionicons/icons';
import type OverlayLogService from '../services/overlay-log.ts';

/** IonActionSheet inline and from code (`useIonActionSheet`). The chosen button's `role` and `data` come back. */
export default class ActionSheetsSection extends Component {
  @service('overlay-log') declare log: OverlayLogService;

  @tracked open = false;

  actionSheet = useIonActionSheet(this);

  buttons: ActionSheetButton[] = [
    { text: 'Share', icon: shareOutline, data: { action: 'share' } },
    { text: 'Favorite', icon: heartOutline, data: { action: 'favorite' } },
    { text: 'Delete', role: 'destructive', icon: trashOutline, data: { action: 'delete' } },
    { text: 'Cancel', role: 'cancel', icon: close },
  ];

  show = () => (this.open = true);

  dismissed = (event: CustomEvent<OverlayEventDetail>) => {
    this.open = false;
    this.log.dismissed('IonActionSheet', event);
  };

  presentHook = () =>
    this.actionSheet.present({
      header: 'Sort by',
      buttons: [
        { text: 'Newest first', data: 'newest' },
        { text: 'Oldest first', data: 'oldest' },
        { text: 'Name', data: 'name' },
        { text: 'Cancel', role: 'cancel' },
      ],
      onDidDismiss: (event) => this.log.dismissed('useIonActionSheet', event),
    });

  <template>
    <IonList @inset={{true}} id="action-sheets">
      <IonListHeader><IonLabel>IonActionSheet</IonLabel></IonListHeader>
      <IonItem @button={{true}} @detail={{false}} id="action-sheet-inline" {{on "click" this.show}}>
        <IonLabel><h2>Inline</h2><p>@isOpen · buttons with icons, role and data</p></IonLabel>
      </IonItem>
      <IonItem @button={{true}} @detail={{false}} id="action-sheet-hook" {{on "click" this.presentHook}}>
        <IonLabel><h2>useIonActionSheet(this)</h2><p>present(options) · tap outside: role "backdrop"</p></IonLabel>
      </IonItem>
    </IonList>

    <IonActionSheet
      @isOpen={{this.open}}
      @header="Photo"
      @subHeader="IMG_0412.heic"
      @buttons={{this.buttons}}
      @onDidDismiss={{this.dismissed}}
    />
  </template>
}
