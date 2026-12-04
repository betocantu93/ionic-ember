import type { TOC } from '@ember/component/template-only';
import { hash, fn } from '@ember/helper';
import {
  IonHeader,
  IonToolbar,
  IonButtons,
  IonButton,
  IonTitle,
  IonContent,
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
  IonNavLink,
  onIonViewWillEnter,
  onIonViewDidEnter,
  onIonViewWillLeave,
  onIonViewDidLeave,
} from 'ionic-ember';
import NavDetail from './detail.gts';
import { PLANETS } from './log.ts';
import type { NavLog } from './log.ts';

export interface NavRootSignature {
  Args: { log: NavLog; close: () => void };
}

/** The nav's root page: `@log` and `@close` come from the `IonNav`'s `@rootParams`. */
const NavRoot: TOC<NavRootSignature> = <template>
  <IonHeader>
    <IonToolbar>
      <IonTitle>Planets</IonTitle>
      <IonButtons slot="end">
        <IonButton id="nav-close" @onClick={{@close}}>Close</IonButton>
      </IonButtons>
    </IonToolbar>
  </IonHeader>
  <IonContent
    data-nav-page="root"
    {{onIonViewWillEnter (fn @log.add "Planets" "willEnter")}}
    {{onIonViewDidEnter (fn @log.add "Planets" "didEnter")}}
    {{onIonViewWillLeave (fn @log.add "Planets" "willLeave")}}
    {{onIonViewDidLeave (fn @log.add "Planets" "didLeave")}}
  >
    <IonList>
      {{#each PLANETS as |planet|}}
        <IonNavLink
          @routerDirection="forward"
          @component={{NavDetail}}
          @componentProps={{hash planet=planet log=@log}}
        >
          <IonItem @button={{true}} @detail={{true}}>
            <IonLabel>{{planet.name}}</IonLabel>
          </IonItem>
        </IonNavLink>
      {{/each}}
    </IonList>
    <IonList>
      <IonListHeader><IonLabel>Lifecycle</IonLabel></IonListHeader>
      {{#each @log.entries as |entry|}}
        <IonItem lines="none" class="demo-log-entry"><IonLabel
            class="demo-value"
          >{{entry}}</IonLabel></IonItem>
      {{/each}}
    </IonList>
  </IonContent>
</template>;

export default NavRoot;
