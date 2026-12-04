import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { hash } from '@ember/helper';
import {
  IonButton,
  IonModal,
  IonNav,
  IonList,
  IonItem,
  IonLabel,
  IonText,
} from 'ionic-ember';
import NavRoot from './nav/root.gts';
import { NavLog } from './nav/log.ts';

/**
 * "Nav in a modal": the modal hosts its own URL-less stack. Pages are Glimmer components; `IonNavLink` and
 * `nav.push` render them through the nav's delegate with this app's owner.
 */
export default class NavDemo extends Component {
  @tracked isOpen = false;
  log = new NavLog();

  open = () => {
    this.log.clear();
    this.isOpen = true;
  };

  close = () => (this.isOpen = false);

  <template>
    <div class="demo-section">
      <h2>IonNav in a modal</h2>
      <IonText color="medium"><p class="demo-note">The modal holds an IonNav:
          pages are pushed and popped inside it, the URL never changes. Push a
          planet with IonNavLink, the next one with
          <code>nav.push()</code>, go back with the back button or swipe, or pop
          to the root.</p></IonText>
      <IonButton expand="block" id="nav-open" @onClick={{this.open}}>Open the
        modal</IonButton>

      <h2>Lifecycle</h2>
    </div>
    <IonList id="nav-log">
      {{#each this.log.entries as |entry|}}
        <IonItem lines="none" class="demo-log-entry"><IonLabel
            class="demo-value"
          >{{entry}}</IonLabel></IonItem>
      {{else}}
        <IonItem lines="none"><IonLabel color="medium">Open the modal to see
            ionViewWillEnter, DidEnter, WillLeave and DidLeave of each page.</IonLabel></IonItem>
      {{/each}}
    </IonList>

    <IonModal @isOpen={{this.isOpen}} @onDidDismiss={{this.close}}>
      <IonNav
        @root={{NavRoot}}
        @rootParams={{hash log=this.log close=this.close}}
      />
    </IonModal>
  </template>
}
