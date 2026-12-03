import Component from '@glimmer/component';
import { getOwner } from '@ember/owner';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import type { ComponentProps, Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-nav.js';
import ionBind from '../modifiers/ion-bind.ts';
import type { NativeArgs } from '../types.ts';
import { EmberDelegate } from '../overlays/delegate.ts';

defineCustomElement();

/** A page for `IonNav`: a Glimmer component (class or template-only), a tag name, or an element. */
export type NavPage = object | string | HTMLElement;

export interface IonNavSignature {
  Element: HTMLIonNavElement;
  Args: Partial<Omit<Components.IonNav, 'root' | 'rootParams' | 'delegate'>> &
    NativeArgs & {
      root?: NavPage;
      /** Args of the root page. Own getters stay reactive. */
      rootParams?: ComponentProps;
      onIonNavWillChange?: (event: CustomEvent<void>) => void;
      onIonNavDidChange?: (event: CustomEvent<void>) => void;
    };
}

/**
 * `<ion-nav>` (@ionic/react `IonNav`): a URL-less stack. `@root`, and the components given to `push`,
 * `setRoot`, `insert` or `IonNavLink`'s `@component`, may be Glimmer components: the nav's delegate renders them
 * with `renderComponent` and this component's owner, with the page params as args.
 *
 *   <IonNav @root={{HomePage}} @rootParams={{hash user=this.user}} {{this.setNav}} />
 *   // nav.push(DetailPage, { get item() { return state.item } })
 */
export default class IonNav extends Component<IonNavSignature> {
  delegate = EmberDelegate(getOwner(this) ?? undefined);

  constructor(owner: Owner, args: IonNavSignature['Args']) {
    super(owner, args);
    // Core destroys its views when the element is disconnected; this covers views left over if it is not.
    registerDestructor(this, () => this.delegate.destroyAll());
  }

  /** The delegate first, so it is set before core reads `root`. */
  get bound(): Record<string, unknown> {
    return {
      delegate: this.delegate,
      ...(this.args as Record<string, unknown>),
    };
  }

  <template>
    <ion-nav {{ionBind this.bound}} ...attributes></ion-nav>
  </template>
}
