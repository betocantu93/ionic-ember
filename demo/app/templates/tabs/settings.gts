import Component from '@glimmer/component';
import type { SegmentChangeEventDetail } from '@ionic/core/components';
import { tracked } from '@glimmer/tracking';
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
  IonSegment,
  IonSegmentButton,
  IonToggle,
  IonNote,
  IonIcon,
  getConfig,
} from 'ionic-ember';
import { logoGithub, bookOutline } from 'ionicons/icons';

/** Mode is read once at startup, so changing it saves the choice and reloads; the palette switches in place. */
export default class SettingsPage extends Component {
  @tracked dark = document.documentElement.classList.contains('ion-palette-dark');

  get mode(): string {
    return getConfig()?.get('mode') === 'md' ? 'md' : 'ios';
  }

  setMode = (event: CustomEvent<SegmentChangeEventDetail>) => {
    const mode = String(event.detail.value ?? '');
    if (!mode || mode === this.mode) return;
    localStorage.setItem('demo:ionic:mode', mode);
    const url = new URL(window.location.href);
    url.searchParams.delete('ionic:mode');
    window.location.replace(url);
  };

  setDark = (dark: boolean) => {
    this.dark = dark;
    localStorage.setItem('demo:dark', dark ? '1' : '0');
    document.documentElement.classList.toggle('ion-palette-dark', dark);
  };

  <template>
    <IonPage>
      <IonHeader><IonToolbar><IonTitle>Settings</IonTitle></IonToolbar></IonHeader>
      <IonContent class="grouped">
        <IonHeader @collapse="condense"><IonToolbar><IonTitle size="large">Settings</IonTitle></IonToolbar></IonHeader>
        <IonList @inset={{true}}>
          <IonListHeader><IonLabel>Mode</IonLabel></IonListHeader>
          <IonItem>
            <IonSegment @value={{this.mode}} @onIonChange={{this.setMode}} id="mode">
              <IonSegmentButton @value="ios"><IonLabel>iOS</IonLabel></IonSegmentButton>
              <IonSegmentButton @value="md"><IonLabel>Material</IonLabel></IonSegmentButton>
            </IonSegment>
          </IonItem>
        </IonList>
        <IonList @inset={{true}}>
          <IonItem>
            <IonToggle @checked={{this.dark}} @onUpdate={{this.setDark}} id="dark">Dark palette</IonToggle>
          </IonItem>
        </IonList>
        <IonList @inset={{true}}>
          <IonListHeader><IonLabel>About</IonLabel></IonListHeader>
          <IonItem>
            <IonLabel class="ion-text-wrap">
              <p>ionic-ember: Ionic Framework 9 for Ember. Every screen of this app is a Glimmer component; pages live
                in Ember's router (hash location).</p>
            </IonLabel>
          </IonItem>
          <IonItem @href="https://github.com/betocantu93/ionic-ember" @target="_blank" @rel="noopener" @detail={{true}}>
            <IonIcon slot="start" @icon={{logoGithub}} aria-hidden="true" />
            <IonLabel>Source on GitHub</IonLabel>
          </IonItem>
          <IonItem @href="https://betocantu93.github.io/ionic-ember/" @target="_blank" @rel="noopener" @detail={{true}}>
            <IonIcon slot="start" @icon={{bookOutline}} aria-hidden="true" />
            <IonLabel>Documentation</IonLabel>
          </IonItem>
          <IonItem><IonLabel>Ionic core</IonLabel><IonNote slot="end">9.0.15</IonNote></IonItem>
          <IonItem><IonLabel>Mode</IonLabel><IonNote slot="end">{{this.mode}}</IonNote></IonItem>
        </IonList>
      </IonContent>
    </IonPage>
  </template>
}
