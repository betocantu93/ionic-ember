import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-fab-button.js';
import { on } from '@ember/modifier';
import ionBind from '../../modifiers/ion-bind.ts';
import type { HrefArgs } from '../../nav/types.ts';
import type { NativeArgs } from '../../types.ts';
import RoutingComponent from './routing-base.ts';

defineCustomElement();

export interface IonFabButtonSignature {
  Element: HTMLIonFabButtonElement;
  Args: Omit<Partial<Components.IonFabButton>, keyof HrefArgs> &
    NativeArgs &
    HrefArgs & {
      [event: `on${string}`]: ((event: CustomEvent) => void) | undefined;
    };
  Blocks: { default: [] };
}

/** `<ion-fab-button>` with `@routerLink` / `@route` support (@ionic/react `createRoutingComponent`). */
export default class IonFabButton extends RoutingComponent<IonFabButtonSignature> {
  <template>
    <ion-fab-button
      ...attributes
      {{ionBind this.bound}}
      {{on "click" this.onClick}}
      {{this.link}}
    >{{yield}}</ion-fab-button>
  </template>
}
