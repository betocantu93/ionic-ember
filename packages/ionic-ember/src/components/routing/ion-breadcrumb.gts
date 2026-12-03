import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-breadcrumb.js';
import { on } from '@ember/modifier';
import ionBind from '../../modifiers/ion-bind.ts';
import type { HrefArgs } from '../../nav/types.ts';
import type { NativeArgs } from '../../types.ts';
import RoutingComponent from './routing-base.ts';

defineCustomElement();

export interface IonBreadcrumbSignature {
  Element: HTMLIonBreadcrumbElement;
  Args: Omit<Partial<Components.IonBreadcrumb>, keyof HrefArgs> &
    NativeArgs &
    HrefArgs & {
      [event: `on${string}`]: ((event: CustomEvent) => void) | undefined;
    };
  Blocks: { default: [] };
}

/** `<ion-breadcrumb>` with `@routerLink` / `@route` support (@ionic/react `createRoutingComponent`). */
export default class IonBreadcrumb extends RoutingComponent<IonBreadcrumbSignature> {
  <template>
    <ion-breadcrumb
      ...attributes
      {{ionBind this.bound}}
      {{on "click" this.onClick}}
      {{this.link}}
    >{{yield}}</ion-breadcrumb>
  </template>
}
