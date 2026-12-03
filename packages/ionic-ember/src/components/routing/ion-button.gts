import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-button.js';
import { on } from '@ember/modifier';
import ionBind from '../../modifiers/ion-bind.ts';
import type { HrefArgs } from '../../nav/types.ts';
import type { NativeArgs } from '../../types.ts';
import RoutingComponent from './routing-base.ts';

defineCustomElement();

export interface IonButtonSignature {
  Element: HTMLIonButtonElement;
  Args: Omit<Partial<Components.IonButton>, keyof HrefArgs> &
    NativeArgs &
    HrefArgs & {
      [event: `on${string}`]: ((event: CustomEvent) => void) | undefined;
    };
  Blocks: { default: [] };
}

/** `<ion-button>` with `@routerLink` / `@route` support (@ionic/react `createRoutingComponent`). */
export default class IonButton extends RoutingComponent<IonButtonSignature> {
  <template>
    <ion-button
      ...attributes
      {{ionBind this.bound}}
      {{on "click" this.onClick}}
      {{this.link}}
    >{{yield}}</ion-button>
  </template>
}
