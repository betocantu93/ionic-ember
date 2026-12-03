import type { TOC } from '@ember/component/template-only';
import { IonPage, IonHeader, IonToolbar, IonTitle, IonButtons, IonBackButton, IonContent, IonButton } from 'ionic-ember';

const next = (id: string) => String(Number(id) + 1);

const Item: TOC<{ Args: { model: { id: string } } }> = <template>
  <IonPage class="item-page" data-id={{@model.id}}>
    <IonHeader><IonToolbar>
      <IonButtons slot="start"><IonBackButton @defaultHref="/" /></IonButtons>
      <IonTitle>Item {{@model.id}}</IonTitle>
    </IonToolbar></IonHeader>
    <IonContent>
      <IonButton class="next" @route="item" @model={{next @model.id}}>Next</IonButton>
    </IonContent>
  </IonPage>
</template>;

export default Item;
