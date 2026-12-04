import type { TOC } from '@ember/component/template-only';
import { IonPage, IonHeader, IonToolbar, IonButtons, IonBackButton, IonTitle, IonContent } from 'ionic-ember';
import type { Demo } from '../../demos/index.ts';

/** One page per demo: two stacked demos are two views of this route, each with its own `@model`. */
const ComponentPage: TOC<{ Args: { model: Demo } }> = <template>
  <IonPage data-demo-page={{@model.name}}>
    <IonHeader><IonToolbar>
        <IonButtons slot="start"><IonBackButton @defaultHref="/components" /></IonButtons>
        <IonTitle>{{@model.title}}</IonTitle>
      </IonToolbar></IonHeader>
    <IonContent>
      <@model.component />
      <div style="height: 32px"></div>
    </IonContent>
  </IonPage>
</template>;

export default ComponentPage;
