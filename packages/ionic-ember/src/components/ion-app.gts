import Component from '@glimmer/component';
import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-app.js';
import ionBind from '../modifiers/ion-bind.ts';
import type { NativeArgs } from '../types.ts';

defineCustomElement();

export interface IonAppSignature {
  Element: HTMLIonAppElement;
  Args: Partial<Components.IonApp> & NativeArgs;
  Blocks: { default: [] };
}

/**
 * `<ion-app>`. Unlike @ionic/react there is no overlay manager: overlay content is rendered with `renderComponent`
 * into the overlay element (see `EmberDelegate`), so nothing has to be portaled through the app.
 */
export default class IonApp extends Component<IonAppSignature> {
  <template>
    <ion-app {{ionBind this.args}} ...attributes>{{yield}}</ion-app>
  </template>
}
