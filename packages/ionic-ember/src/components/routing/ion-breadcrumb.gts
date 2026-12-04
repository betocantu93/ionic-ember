import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-breadcrumb.js';
import { on } from '@ember/modifier';
import { action } from '@ember/object';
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
  /**
   * When `ion-breadcrumbs` collapses, the `…` button is in the shadow root of a hidden breadcrumb, so its click also
   * reaches that breadcrumb's host. It expands the trail (core's `collapsedClick`); it is not a click on the link.
   * React's `createRoutingComponent` navigates there too; core with a plain `href` does not.
   */
  @action
  override onClick(event: MouseEvent): void {
    const onIndicator = event
      .composedPath()
      .some(
        (node) =>
          node instanceof Element &&
          node.getAttribute('part') === 'collapsed-indicator',
      );
    if (!onIndicator) super.onClick(event);
  }

  <template>
    <ion-breadcrumb
      ...attributes
      {{ionBind this.bound}}
      {{on "click" this.onClick}}
      {{this.link}}
    >{{yield}}</ion-breadcrumb>
  </template>
}
