import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import {
  IonButton,
  IonButtons,
  IonIcon,
  IonFab,
  IonFabButton,
  IonFabList,
  IonRippleEffect,
  IonToolbar,
  IonTitle,
} from 'ionic-ember';
import { add, heart, share, logoGithub, chevronUp, star } from 'ionicons/icons';

export default class ButtonsDemo extends Component {
  @tracked taps = 0;

  tap = () => this.taps++;

  <template>
    <div class="demo-section">
      <h2>Fill</h2>
      <div class="demo-row">
        <IonButton>Solid</IonButton>
        <IonButton fill="outline">Outline</IonButton>
        <IonButton fill="clear">Clear</IonButton>
      </div>

      <h2>Colors</h2>
      <div class="demo-row">
        <IonButton color="primary">Primary</IonButton>
        <IonButton color="secondary">Secondary</IonButton>
        <IonButton color="success">Success</IonButton>
        <IonButton color="warning">Warning</IonButton>
        <IonButton color="danger">Danger</IonButton>
        <IonButton color="medium">Medium</IonButton>
        <IonButton color="dark">Dark</IonButton>
      </div>

      <h2>Size, shape, expand</h2>
      <div class="demo-row">
        <IonButton size="small">Small</IonButton>
        <IonButton>Default</IonButton>
        <IonButton size="large">Large</IonButton>
        <IonButton shape="round">Round</IonButton>
        <IonButton @disabled={{true}}>Disabled</IonButton>
      </div>
      <IonButton expand="block">Block</IonButton>
      <IonButton expand="full">Full</IonButton>

      <h2>Icons</h2>
      <div class="demo-row">
        <IonButton><IonIcon slot="start" @icon={{star}} />Start</IonButton>
        <IonButton fill="outline">End<IonIcon slot="end" @icon={{heart}} /></IonButton>
        <IonButton aria-label="Share"><IonIcon slot="icon-only" @icon={{share}} /></IonButton>
      </div>

      <h2>Events</h2>
      <div class="demo-row">
        <IonButton id="tap-button" @onClick={{this.tap}}>Tap me</IonButton>
        <span class="demo-value">taps: {{this.taps}}</span>
      </div>

      <h2>Links</h2>
      <div class="demo-row">
        <IonButton fill="outline" @routerLink="/components/inputs">routerLink (push)</IonButton>
        <IonButton fill="clear" @href="https://ionicframework.com" @target="_blank">
          <IonIcon slot="start" @icon={{logoGithub}} />href
        </IonButton>
      </div>

      <h2>IonButtons in a toolbar</h2>
    </div>
    <IonToolbar>
      <IonButtons slot="start"><IonButton>Cancel</IonButton></IonButtons>
      <IonTitle>Edit</IonTitle>
      <IonButtons slot="end"><IonButton @strong={{true}}>Done</IonButton></IonButtons>
    </IonToolbar>

    <div class="demo-section">
      <h2>IonRippleEffect</h2>
      <div class="ion-activatable ripple-box">
        Any element with
        <code>ion-activatable</code>
        <IonRippleEffect />
      </div>

      <h2>IonFab</h2>
      <div class="fab-box">
        <IonFab @vertical="bottom" @horizontal="end">
          <IonFabButton aria-label="Add"><IonIcon @icon={{add}} /></IonFabButton>
        </IonFab>
        <IonFab @vertical="bottom" @horizontal="start">
          <IonFabButton size="small" color="secondary" aria-label="More"><IonIcon @icon={{chevronUp}} /></IonFabButton>
          <IonFabList @side="top">
            <IonFabButton aria-label="Share"><IonIcon @icon={{share}} /></IonFabButton>
            <IonFabButton aria-label="Like"><IonIcon @icon={{heart}} /></IonFabButton>
          </IonFabList>
        </IonFab>
      </div>
    </div>
  </template>
}
