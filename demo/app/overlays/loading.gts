import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import type { OverlayEventDetail } from '@ionic/core/components';
import { IonList, IonListHeader, IonItem, IonLabel, IonLoading, useIonLoading } from 'ionic-ember';
import type OverlayLogService from '../services/overlay-log.ts';

/** IonLoading inline (closes itself after `@duration`) and from code (`useIonLoading`, dismissed by a timer). */
export default class LoadingSection extends Component {
  @service('overlay-log') declare log: OverlayLogService;

  @tracked open = false;

  loading = useIonLoading(this);
  private timer: ReturnType<typeof setTimeout> | undefined;

  constructor(owner: Owner, args: object) {
    super(owner, args);
    registerDestructor(this, () => clearTimeout(this.timer));
  }

  show = () => (this.open = true);

  dismissed = (event: CustomEvent<OverlayEventDetail>) => {
    this.open = false;
    this.log.dismissed('IonLoading', event);
  };

  /** Stands in for a request: the work finishes, then the code dismisses the indicator. */
  presentHook = async () => {
    await this.loading.present({
      message: 'Uploading 3 photos…',
      spinner: 'circles',
      onDidDismiss: (event) => this.log.dismissed('useIonLoading', event),
    });
    clearTimeout(this.timer);
    this.timer = setTimeout(() => void this.loading.dismiss(), 1500);
  };

  <template>
    <IonList @inset={{true}} id="loading">
      <IonListHeader><IonLabel>IonLoading</IonLabel></IonListHeader>
      <IonItem @button={{true}} @detail={{false}} id="loading-inline" {{on "click" this.show}}>
        <IonLabel><h2>Inline</h2><p>@isOpen · closes itself after @duration 2000</p></IonLabel>
      </IonItem>
      <IonItem @button={{true}} @detail={{false}} id="loading-hook" {{on "click" this.presentHook}}>
        <IonLabel><h2>useIonLoading(this)</h2><p>present(), then dismiss() when the work is done</p></IonLabel>
      </IonItem>
    </IonList>

    <IonLoading @isOpen={{this.open}} @message="Syncing…" @duration={{2000}} @onDidDismiss={{this.dismissed}} />
  </template>
}
