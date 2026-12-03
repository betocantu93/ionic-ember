import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-router-link.js';
import { on } from '@ember/modifier';
import ionBind from '../../modifiers/ion-bind.ts';
import type { HrefArgs } from '../../nav/types.ts';
import type { NativeArgs } from '../../types.ts';
import RoutingComponent from './routing-base.ts';

defineCustomElement();

export interface IonRouterLinkSignature {
  Element: HTMLIonRouterLinkElement;
  Args: Omit<Partial<Components.IonRouterLink>, keyof HrefArgs> &
    NativeArgs &
    HrefArgs & {
      [event: `on${string}`]: ((event: CustomEvent) => void) | undefined;
    };
  Blocks: { default: [] };
}

/** `<ion-router-link>` with `@routerLink` / `@route` support (@ionic/react `createRoutingComponent`). */
export default class IonRouterLink extends RoutingComponent<IonRouterLinkSignature> {
  <template>
    <ion-router-link
      ...attributes
      {{ionBind this.bound}}
      {{on "click" this.onClick}}
      {{this.link}}
    >{{yield}}</ion-router-link>
  </template>
}
