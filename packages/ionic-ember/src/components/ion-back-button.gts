import Component from '@glimmer/component';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-back-button.js';
import ionBind from '../modifiers/ion-bind.ts';
import { getNavContext } from '../nav/nav-context.ts';
import type { NativeArgs } from '../types.ts';
import { getConfig } from '../setup.ts';

defineCustomElement();

export interface IonBackButtonSignature {
  Element: HTMLIonBackButtonElement;
  Args: Partial<Components.IonBackButton> & NativeArgs;
  Blocks: { default: [] };
}

/**
 * `<ion-back-button>` (@ionic/react `IonBackButton`).
 *
 * - Inside an `ion-nav`: nothing here, core pops the nav.
 * - With an Ionic router: `navContext.goBack(@defaultHref, @routerAnimation)`.
 * - Without one: `location.href = defaultHref`, like React.
 *
 * `defaultHref` falls back to the `backButtonDefaultHref` config, as in @ionic/vue (core only shows the button once
 * it has a href, so a config-only button would otherwise be visible but do nothing).
 */
export default class IonBackButton extends Component<IonBackButtonSignature> {
  @action
  onClick(event: MouseEvent): void {
    const target = event.target as HTMLElement | null;
    if (target && target.closest('ion-nav') !== null) return;

    const defaultHref =
      this.args.defaultHref ??
      (getConfig()?.get('backButtonDefaultHref') as string | undefined);
    const nav = getNavContext(this);
    if (nav.hasIonicRouter()) {
      event.stopPropagation();
      nav.goBack(defaultHref, this.args.routerAnimation);
    } else if (defaultHref !== undefined) {
      window.location.href = defaultHref;
    }
  }

  <template>
    <ion-back-button
      {{on "click" this.onClick}}
      {{ionBind this.args}}
      ...attributes
    >{{yield}}</ion-back-button>
  </template>
}
