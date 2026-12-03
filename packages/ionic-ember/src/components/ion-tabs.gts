import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-tabs.js';
import ionBind from '../modifiers/ion-bind.ts';
import { getNavContext } from '../nav/nav-context.ts';
import type { NativeArgs } from '../types.ts';
import IonPage from './ion-page.gts';
import { TABS, TAB_BARS, inspectTabs, tabOf } from './tabs/registry.ts';
import type {
  TabBarHandle,
  TabsChangeHandler,
  TabsHandle,
} from './tabs/registry.ts';

defineCustomElement();

/** @ionic/react's `IonTabsContextState`, yielded by `<IonTabs as |tabs|>` (`tabBarProps` is internal here). */
export interface IonTabsContextState {
  readonly activeTab: string | undefined;
  selectTab(tab: string): boolean;
  readonly hasRouterOutlet: boolean;
}

export interface IonTabsSignature {
  /** With an Ionic router, attributes and modifiers apply to both the page `div` and `ion-tabs`. */
  Element: HTMLIonTabsElement | HTMLDivElement;
  Args: Partial<Components.IonTabs> &
    NativeArgs & {
      onIonTabsWillChange?: TabsChangeHandler;
      onIonTabsDidChange?: TabsChangeHandler;
    };
  Blocks: { default: [IonTabsContextState] };
}

class TabsContext implements IonTabsContextState {
  @tracked activeTab: string | undefined = undefined;
  @tracked hasRouterOutlet = false;

  private readonly tabs: IonTabs;

  constructor(tabs: IonTabs) {
    this.tabs = tabs;
  }

  selectTab = (tab: string): boolean => this.tabs.selectTab(tab);
}

/**
 * `<ion-tabs>` (@ionic/react `IonTabs`).
 *
 * React decides between basic tabs and routed tabs by looking at its children; Glimmer cannot, so this looks at the
 * DOM once it is rendered: an `ion-router-outlet` means routed tabs (the tab bar navigates through the nav
 * context), `ion-tab` children mean basic tabs (core switches tabs itself). Neither, or both, throws React's errors.
 *
 * With an Ionic router (`navContext.hasIonicRouter()`), the tabs are wrapped in an `IonPage`, as React wraps them
 * in a `PageManager`. That choice is made before render, from the context alone. As in React, the attributes land
 * on both the page and `ion-tabs`.
 */
export default class IonTabs extends Component<IonTabsSignature> {
  context = new TabsContext(this);
  hasIonicRouter = getNavContext(this).hasIonicRouter();
  private tabsEl?: HTMLIonTabsElement;
  private routed = false;

  /** Args for `ionBind`: `ionTabsDidChange` also updates the yielded `activeTab` (basic tabs). */
  get bound(): Record<string, unknown> {
    return {
      ...(this.args as Record<string, unknown>),
      onIonTabsDidChange: this.onDidChange,
    };
  }

  onDidChange = (event: CustomEvent<{ tab: string }>): void => {
    if (!this.routed) this.context.activeTab = event.detail.tab;
    this.args.onIonTabsDidChange?.(event);
  };

  selectTab(tab: string): boolean {
    const el = this.tabsEl;
    if (!el) return false;
    if (this.routed) return this.findTabBar(el)?.selectTab(tab) ?? false;
    const hasTab = Array.from(el.querySelectorAll('ion-tab')).some(
      (t) => tabOf(t) === tab,
    );
    if (!hasTab) return false;
    void el.select(tab);
    return true;
  }

  private findTabBar(el: HTMLIonTabsElement): TabBarHandle | undefined {
    const bar = Array.from(el.querySelectorAll('ion-tab-bar')).find(
      (b) => b.closest('ion-tabs') === el,
    );
    return bar ? TAB_BARS.get(bar) : undefined;
  }

  setup = modifier((el: HTMLIonTabsElement) => {
    const { hasRouterOutlet, hasTab } = inspectTabs(el);
    if (!hasRouterOutlet && !hasTab) {
      throw new Error('IonTabs must contain an IonRouterOutlet or an IonTab');
    }
    if (hasRouterOutlet && hasTab) {
      throw new Error(
        'IonTabs cannot contain an IonRouterOutlet and an IonTab at the same time',
      );
    }
    this.tabsEl = el;
    this.routed = hasRouterOutlet;
    // Tracked state read by the block: update it after this render, not during it.
    if (hasRouterOutlet)
      void Promise.resolve().then(() => (this.context.hasRouterOutlet = true));

    const args = this.args;
    const context = this.context;
    const handle: TabsHandle = {
      hasRouterOutlet,
      // Basic tabs: core emits the change events itself, so the tab bar gets no handlers (React: `tabBarProps`).
      get onIonTabsWillChange() {
        return hasRouterOutlet ? args.onIonTabsWillChange : undefined;
      },
      get onIonTabsDidChange() {
        return hasRouterOutlet ? args.onIonTabsDidChange : undefined;
      },
      setActiveTab(tab: string) {
        if (!hasRouterOutlet || context.activeTab === tab) return;
        void Promise.resolve().then(() => (context.activeTab = tab));
      },
    };
    TABS.set(el, handle);
    // React's componentDidMount: grab the tab bar's initial active tab (its modifier may have run first).
    if (hasRouterOutlet) {
      const initial = this.findTabBar(el)?.activeTab;
      if (initial !== undefined) handle.setActiveTab(initial);
    }
    return () => {
      TABS.delete(el);
      this.tabsEl = undefined;
    };
  });

  <template>
    {{#if this.hasIonicRouter}}
      <IonPage ...attributes>
        <ion-tabs {{this.setup}} {{ionBind this.bound}} ...attributes>{{yield
            this.context
          }}</ion-tabs>
      </IonPage>
    {{else}}
      <ion-tabs {{this.setup}} {{ionBind this.bound}} ...attributes>{{yield
          this.context
        }}</ion-tabs>
    {{/if}}
  </template>
}
