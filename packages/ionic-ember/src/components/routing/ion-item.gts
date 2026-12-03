import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-item.js';
import { on } from '@ember/modifier';
import ionBind from '../../modifiers/ion-bind.ts';
import type { HrefArgs } from '../../nav/types.ts';
import type { NativeArgs } from '../../types.ts';
import RoutingComponent from './routing-base.ts';

defineCustomElement();

export interface IonItemSignature {
  Element: HTMLIonItemElement;
  Args: Omit<Partial<Components.IonItem>, keyof HrefArgs> &
    NativeArgs &
    HrefArgs & {
      [event: `on${string}`]: ((event: CustomEvent) => void) | undefined;
    };
  Blocks: { default: [] };
}

/** `<ion-item>` with `@routerLink` / `@route` support (@ionic/react `createRoutingComponent`). */
export default class IonItem extends RoutingComponent<IonItemSignature> {
  <template>
    <ion-item
      ...attributes
      {{ionBind this.bound}}
      {{on "click" this.onClick}}
      {{this.link}}
    >{{yield}}</ion-item>
  </template>
}
