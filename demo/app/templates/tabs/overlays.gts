import Component from '@glimmer/component';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonContent,
  IonFooter,
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
  IonButton,
  IonText,
} from 'ionic-ember';
import AlertsSection from '../../overlays/alerts.gts';
import ActionSheetsSection from '../../overlays/action-sheets.gts';
import ToastsSection from '../../overlays/toasts.gts';
import LoadingSection from '../../overlays/loading.gts';
import ModalsSection from '../../overlays/modals.gts';
import PopoversSection from '../../overlays/popovers.gts';
import type OverlayLogService from '../../services/overlay-log.ts';

/**
 * Every overlay, inline (`@isOpen`, `@trigger`) and from code (`useIon*`, controllers). Each reports the `role` and
 * `data` it was dismissed with to `service:overlay-log`: the footer shows the last one, the list at the end all.
 */
export default class OverlaysPage extends Component {
  @service('overlay-log') declare log: OverlayLogService;

  <template>
    <IonPage>
      <IonHeader><IonToolbar><IonTitle>Overlays</IonTitle></IonToolbar></IonHeader>
      <IonContent class="grouped">
        <IonHeader @collapse="condense"><IonToolbar><IonTitle size="large">Overlays</IonTitle></IonToolbar></IonHeader>

        <div class="demo-section overlays-intro">
          <IonText color="medium">
            <p>Each overlay inline (<code>@isOpen</code>,
              <code>@trigger</code>) and from code (<code>useIon*</code>, controllers). The bar at the bottom shows the
              <code>role</code>
              and
              <code>data</code>
              the last one was dismissed with.</p>
          </IonText>
        </div>

        <ModalsSection />
        <PopoversSection />
        <AlertsSection />
        <ActionSheetsSection />
        <ToastsSection />
        <LoadingSection />

        <IonList @inset={{true}} id="overlay-log">
          <IonListHeader>
            <IonLabel>Log</IonLabel>
            <IonButton id="overlay-log-clear" {{on "click" this.log.clear}}>Clear</IonButton>
          </IonListHeader>
          {{#each this.log.entries as |entry|}}
            <IonItem class="overlay-log-entry">
              <IonLabel class="ion-text-wrap">
                <h3>{{entry.source}}</h3>
                <p class="demo-value">role: {{entry.role}} · data: {{entry.data}}</p>
              </IonLabel>
            </IonItem>
          {{else}}
            <IonItem><IonLabel color="medium">Nothing yet</IonLabel></IonItem>
          {{/each}}
        </IonList>
      </IonContent>
      <IonFooter id="overlay-log-footer">
        <IonToolbar>
          <div class="overlay-log-last" id="overlay-log-last" aria-live="polite">
            {{#if this.log.last}}
              <strong>{{this.log.last.source}}</strong>
              <span class="demo-value">role: {{this.log.last.role}} · data: {{this.log.last.data}}</span>
            {{else}}
              <span class="demo-value">Open an overlay: its role and data show here</span>
            {{/if}}
          </div>
        </IonToolbar>
      </IonFooter>
    </IonPage>
  </template>
}
