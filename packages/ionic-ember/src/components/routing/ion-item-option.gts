import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-item-option.js';
import { on } from '@ember/modifier';
import ionBind from '../../modifiers/ion-bind.ts';
import type { HrefArgs } from '../../nav/types.ts';
import type { NativeArgs } from '../../types.ts';
import RoutingComponent from './routing-base.ts';

defineCustomElement();

export interface IonItemOptionSignature {
  Element: HTMLIonItemOptionElement;
  Args: Omit<Partial<Components.IonItemOption>, keyof HrefArgs> &
    NativeArgs &
    HrefArgs & {
      [event: `on${string}`]: ((event: CustomEvent) => void) | undefined;
    };
  Blocks: { default: [] };
}

/** `<ion-item-option>` with `@routerLink` / `@route` support (@ionic/react `createRoutingComponent`). */
export default class IonItemOption extends RoutingComponent<IonItemOptionSignature> {
  <template>
    <ion-item-option
      ...attributes
      {{ionBind this.bound}}
      {{on "click" this.onClick}}
      {{this.link}}
    >{{yield}}</ion-item-option>
  </template>
}
