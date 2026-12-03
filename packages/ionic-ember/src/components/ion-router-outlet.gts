import Component from '@glimmer/component';
import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-router-outlet.js';
import ionBind from '../modifiers/ion-bind.ts';
import type { NativeArgs } from '../types.ts';
import { getNavContext } from '../nav/nav-context.ts';
import type { ComponentLike } from '@glint/template';
import type { AnimationBuilder } from '@ionic/core/components';

defineCustomElement();

export interface IonRouterOutletSignature {
  Element: HTMLIonRouterOutletElement;
  Args: Partial<Components.IonRouterOutlet> &
    NativeArgs & {
      /** Accepted for parity with the routed outlet; it only matters there. */
      ionPage?: boolean;
      /** Routed outlet only: render the children of this route. */
      parentRoute?: string;
    };
  Blocks: { default: [] };
}

type RoutedOutlet = ComponentLike<{
  Element: HTMLIonRouterOutletElement;
  Args: {
    swipeGesture?: boolean;
    animated?: boolean;
    animation?: AnimationBuilder;
    mode?: 'ios' | 'md';
    ionPage?: boolean;
    parentRoute?: string;
    id?: string | null;
  };
}>;

/**
 * `<ion-router-outlet>`. With `ionic-ember-router` set up it renders the routed outlet (page stack, transitions,
 * swipe back), like @ionic/react's `IonRouterOutlet` renders the router's stack manager. Without one it is the plain
 * element and yields its block.
 */
export default class IonRouterOutlet extends Component<IonRouterOutletSignature> {
  /** Everything but `@ionPage`, which is not an element property. */
  get bound(): Record<string, unknown> {
    const args = this.args as Record<string, unknown>;
    const out: Record<string, unknown> = {};
    for (const key of Object.keys(args))
      if (key !== 'ionPage' && key !== 'parentRoute') out[key] = args[key];
    return out;
  }

  get routed(): RoutedOutlet | undefined {
    return getNavContext(this).routerOutlet as RoutedOutlet | undefined;
  }

  <template>
    {{#if this.routed}}
      <this.routed
        @swipeGesture={{@swipeGesture}}
        @animated={{@animated}}
        @animation={{@animation}}
        @mode={{@mode}}
        @ionPage={{@ionPage}}
        @parentRoute={{@parentRoute}}
        @id={{@id}}
        ...attributes
      />
    {{else}}
      <ion-router-outlet
        {{ionBind this.bound}}
        ...attributes
      >{{yield}}</ion-router-outlet>
    {{/if}}
  </template>
}
