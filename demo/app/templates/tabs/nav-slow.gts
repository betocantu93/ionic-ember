import type { TOC } from '@ember/component/template-only';
import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonBackButton,
  IonContent,
  IonButton,
} from 'ionic-ember';

const next = (id: string) => String(Number(id) + 1);

const NavSlow: TOC<{ Args: { model: { id: string; loadedAt: string } } }> = <template>
  <IonPage class="nav-slow" data-id={{@model.id}}>
    <IonHeader><IonToolbar>
        <IonButtons slot="start"><IonBackButton @defaultHref="/navigation" /></IonButtons>
        <IonTitle>Slow {{@model.id}}</IonTitle>
      </IonToolbar></IonHeader>
    <IonContent class="ion-padding">
      <p>Loaded at {{@model.loadedAt}}.</p>
      <p>The push did not wait for the model hook: the loading page went in at once, then this page took its place.
        Going back never waits either.</p>
      <IonButton @routerLink="/navigation/slow/{{next @model.id}}">Next slow page</IonButton>
    </IonContent>
  </IonPage>
</template>;

export default NavSlow;
