import type { TOC } from '@ember/component/template-only';
import { IonNav, IonNavLink, IonHeader, IonToolbar, IonTitle, IonContent, IonButton, IonButtons, IonBackButton } from 'ionic-ember';

const NavDetail: TOC<{ Args: { item: string } }> = <template>
  <IonHeader><IonToolbar>
    <IonButtons slot="start"><IonBackButton data-test-nav-back /></IonButtons>
    <IonTitle>Detalle</IonTitle>
  </IonToolbar></IonHeader>
  <IonContent class="ion-padding"><p data-test-nav-detail>Elemento {{@item}}</p></IonContent>
</template>;

const NavRoot: TOC<{ Args: { label: string } }> = <template>
  <IonHeader><IonToolbar><IonTitle>{{@label}}</IonTitle></IonToolbar></IonHeader>
  <IonContent class="ion-padding">
    <IonNavLink @routerDirection="forward" @component={{NavDetail}} @componentProps={{hash item="7"}}>
      <IonButton data-test-nav-push>Ver elemento 7</IonButton>
    </IonNavLink>
  </IonContent>
</template>;

/** IonNav without an Ember app: pages are Glimmer components rendered by EmberDelegate. */
const NavDemo: TOC<{ Args: { label: string } }> = <template>
  <IonNav data-test-nav @root={{NavRoot}} @rootParams={{hash label=@label}} />
</template>;

export default NavDemo;
