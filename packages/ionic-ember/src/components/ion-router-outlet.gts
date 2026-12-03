import Component from '@glimmer/component';
import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-router-outlet.js';
import ionBind from '../modifiers/ion-bind.ts';
import type { NativeArgs } from '../types.ts';

defineCustomElement();

export interface IonRouterOutletSignature {
  Element: HTMLIonRouterOutletElement;
  Args: Partial<Components.IonRouterOutlet> &
    NativeArgs & {
      /** Accepted for parity with the routed outlet; it only matters there. */
      ionPage?: boolean;
    };
  Blocks: { default: [] };
}

/**
 * Plain `<ion-router-outlet>`, for use without `ionic-ember-router` (@ionic/react's `IonRouterOutlet` when there
 * is no Ionic router). The routed outlet, with a page stack and transitions, is `IonRouterOutlet` from
 * `ionic-ember-router`.
 */
export default class IonRouterOutlet extends Component<IonRouterOutletSignature> {
  /** Everything but `@ionPage`, which is not an element property. */
  get bound(): Record<string, unknown> {
    const args = this.args as Record<string, unknown>;
    const out: Record<string, unknown> = {};
    for (const key of Object.keys(args))
      if (key !== 'ionPage') out[key] = args[key];
    return out;
  }

  <template>
    <ion-router-outlet
      {{ionBind this.bound}}
      ...attributes
    >{{yield}}</ion-router-outlet>
  </template>
}
