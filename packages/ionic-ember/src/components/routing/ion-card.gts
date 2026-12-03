import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-card.js';
import { on } from '@ember/modifier';
import ionBind from '../../modifiers/ion-bind.ts';
import type { HrefArgs } from '../../nav/types.ts';
import type { NativeArgs } from '../../types.ts';
import RoutingComponent from './routing-base.ts';

defineCustomElement();

export interface IonCardSignature {
  Element: HTMLIonCardElement;
  Args: Omit<Partial<Components.IonCard>, keyof HrefArgs> &
    NativeArgs &
    HrefArgs & {
      [event: `on${string}`]: ((event: CustomEvent) => void) | undefined;
    };
  Blocks: { default: [] };
}

/** `<ion-card>` with `@routerLink` / `@route` support (@ionic/react `createRoutingComponent`). */
export default class IonCard extends RoutingComponent<IonCardSignature> {
  <template>
    <ion-card
      ...attributes
      {{ionBind this.bound}}
      {{on "click" this.onClick}}
      {{this.link}}
    >{{yield}}</ion-card>
  </template>
}
