import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import {
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonButton,
  IonContent,
  IonList,
  IonItem,
  IonLabel,
  IonIcon,
  modalController,
} from 'ionic-ember';
import { checkmark } from 'ionicons/icons';

export interface ColorPickerSignature {
  Args: { colors: string[]; current: string };
}

const eq = (a: unknown, b: unknown) => a === b;

/**
 * Contents of the `modalController.create({ component, componentProps })` example. It closes the top modal through
 * the controller, so the caller reads the choice from `await modal.onDidDismiss()`.
 */
export default class ColorPicker extends Component<ColorPickerSignature> {
  choose = (color: string) => void modalController.dismiss(color, 'select');
  cancel = () => void modalController.dismiss(undefined, 'cancel');

  <template>
    <IonHeader>
      <IonToolbar>
        <IonTitle>Accent color</IonTitle>
        <IonButtons slot="end"><IonButton id="color-cancel" {{on "click" this.cancel}}>Cancel</IonButton></IonButtons>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <IonList>
        {{#each @colors as |color|}}
          <IonItem @button={{true}} @detail={{false}} class="color-choice" {{on "click" (fn this.choose color)}}>
            <span slot="start" class="color-swatch ion-color ion-color-{{color}}"></span>
            <IonLabel>{{color}}</IonLabel>
            {{#if (eq color @current)}}<IonIcon slot="end" @icon={{checkmark}} @color="primary" />{{/if}}
          </IonItem>
        {{/each}}
      </IonList>
    </IonContent>
  </template>
}
