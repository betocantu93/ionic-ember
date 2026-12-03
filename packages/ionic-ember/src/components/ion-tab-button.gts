import Component from '@glimmer/component';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { modifier } from 'ember-modifier';
import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-tab-button.js';
import ionBind from '../modifiers/ion-bind.ts';
import type { RouterOptions } from '../nav/types.ts';
import type { NativeArgs } from '../types.ts';
import { TAB_BARS, TAB_BUTTONS, tabOf } from './tabs/registry.ts';
import type { TabButtonClickDetail } from './tabs/registry.ts';

defineCustomElement();

export interface IonTabButtonSignature {
  Element: HTMLIonTabButtonElement;
  Args: Partial<Components.IonTabButton> &
    NativeArgs & {
      routerOptions?: RouterOptions;
      /** Receives the `ionTabButtonClick` CustomEvent (`detail: { tab, href, routeOptions }`), as in React. */
      onClick?: (event: CustomEvent<TabButtonClickDetail>) => void;
    };
  Blocks: { default: [] };
}

const SKIP = ['onClick', 'routerOptions'] as const;

/**
 * `<ion-tab-button>` (@ionic/react `IonTabButton`). A click goes to the `IonTabBar` around it, which calls
 * `@onClick` and then switches tabs; on its own, the button only calls `@onClick`.
 */
export default class IonTabButton extends Component<IonTabButtonSignature> {
  get href(): string | undefined {
    return this.args.href;
  }

  get routerOptions(): unknown {
    return this.args.routerOptions;
  }

  /** `@tab` and `@href` are passed only so the modifier re-runs, and the bar re-reads its buttons, when they change. */
  register = modifier(
    (el: HTMLIonTabButtonElement, positional: [unknown, unknown]) => {
      void positional;
      TAB_BUTTONS.set(el, this);
      const bar = el.closest('ion-tab-bar');
      const handle = bar ? TAB_BARS.get(bar) : undefined;
      handle?.scheduleSync();
      return () => {
        TAB_BUTTONS.delete(el);
        handle?.scheduleSync();
      };
    },
  );

  @action
  onIonTabButtonClick(event: Event): void {
    const el = event.currentTarget as HTMLIonTabButtonElement;
    if (event.target !== el) return;
    const detail: TabButtonClickDetail = {
      tab: tabOf(el)!,
      href: el.href ?? undefined,
      routeOptions: this.args.routerOptions,
    };
    const custom = new CustomEvent<TabButtonClickDetail>('ionTabButtonClick', {
      detail,
    });
    const bar = el.closest('ion-tab-bar');
    const handle = bar ? TAB_BARS.get(bar) : undefined;
    if (handle) handle.onTabButtonClick(custom, this.args.onClick);
    else this.args.onClick?.(custom);
  }

  <template>
    <ion-tab-button
      {{ionBind this.args skip=SKIP}}
      {{this.register @tab @href}}
      {{on "ionTabButtonClick" this.onIonTabButtonClick}}
      ...attributes
    >{{yield}}</ion-tab-button>
  </template>
}
