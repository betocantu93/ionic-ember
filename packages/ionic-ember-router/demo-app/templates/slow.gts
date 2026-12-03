import type { TOC } from '@ember/component/template-only';
import { IonPage, IonHeader, IonToolbar, IonTitle, IonButtons, IonBackButton, IonContent, IonButton } from 'ionic-ember';

const next = (id: string) => String(Number(id) + 1);

const Slow: TOC<{ Args: { model: { id: string; loadedAt: string } } }> = <template>
  <IonPage class="slow-page" data-id={{@model.id}}>
    <IonHeader><IonToolbar>
      <IonButtons slot="start"><IonBackButton @defaultHref="/" /></IonButtons>
      <IonTitle>Slow {{@model.id}}</IonTitle>
    </IonToolbar></IonHeader>
    <IonContent class="ion-padding">
      <p>Loaded at {{@model.loadedAt}}</p>
      <IonButton class="next" @routerLink="/slow/{{next @model.id}}">Next slow page</IonButton>
    </IonContent>
  </IonPage>
</template>;

export default Slow;
