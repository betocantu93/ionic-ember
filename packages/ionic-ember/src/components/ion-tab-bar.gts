import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import { modifier } from 'ember-modifier';
import type Owner from '@ember/owner';
import type { Components } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-tab-bar.js';
import ionBind from '../modifiers/ion-bind.ts';
import { getNavContext } from '../nav/nav-context.ts';
import type { RouteInfo } from '../nav/types.ts';
import type { NativeArgs } from '../types.ts';
import {
  TABS,
  TAB_BARS,
  TAB_BUTTONS,
  inspectTabs,
  tabOf,
} from './tabs/registry.ts';
import type {
  TabBarHandle,
  TabButtonClickDetail,
  TabsChangeHandler,
} from './tabs/registry.ts';

defineCustomElement();

export interface IonTabBarSignature {
  Element: HTMLIonTabBarElement;
  Args: Partial<Omit<Components.IonTabBar, 'selectedTab'>> &
    NativeArgs & {
      onIonTabsWillChange?: TabsChangeHandler;
      onIonTabsDidChange?: TabsChangeHandler;
    };
  Blocks: { default: [] };
}

interface TabUrls {
  originalHref: string | undefined;
  currentHref: string | undefined;
  originalRouteOptions?: unknown;
  currentRouteOptions?: unknown;
}

/**
 * Whether `pathname` is `href` or below it, on a segment boundary (`/home2` does not match `/home`). Copied from
 * @ionic/react's `IonTabBar` (with @ionic/vue's fragment stripping).
 */
export function matchesTab(
  pathname: string,
  href: string | undefined,
): boolean {
  if (href === undefined) return false;
  const hrefPathname = href.split('#')[0]!.split('?')[0]!;
  const normalizedHref =
    hrefPathname.endsWith('/') && hrefPathname !== '/'
      ? hrefPathname.slice(0, -1)
      : hrefPathname;
  return (
    pathname === normalizedHref || pathname.startsWith(normalizedHref + '/')
  );
}

const SKIP = [
  'selectedTab',
  'onIonTabsWillChange',
  'onIonTabsDidChange',
] as const;

/**
 * `<ion-tab-bar>` (@ionic/react `IonTabBar`). Tab buttons are read from the DOM (any `ion-tab-button` that belongs
 * to this bar), not from React children, and re-read when buttons are added, removed or change `@tab` / `@href`.
 *
 * - Routed tabs (an `ion-router-outlet` in the surrounding `IonTabs`): the active tab follows the nav context's
 *   `routeInfo`; a click calls `navContext.changeTab`, a click on the active tab `navContext.resetTab`, and each tab
 *   remembers the last URL it showed (React's `originalHref` / `currentHref`).
 * - Basic tabs, or a tab bar on its own: nothing navigates. The first tab is selected when no `href` matches the URL,
 *   and a click selects the tab, as in @ionic/vue (FW-7656).
 */
export default class IonTabBar
  extends Component<IonTabBarSignature>
  implements TabBarHandle
{
  private tabs = new Map<string, TabUrls>();
  activeTab: string | undefined = undefined;
  private el?: HTMLIonTabBarElement;
  private observer?: MutationObserver;
  private syncQueued = false;
  private nav = getNavContext(this);

  constructor(owner: Owner, args: IonTabBarSignature['Args']) {
    super(owner, args);
    registerDestructor(this, () => {
      this.observer?.disconnect();
      if (this.el) TAB_BARS.delete(this.el);
      this.el = undefined;
    });
  }

  /** Tracked in the router's implementation, so `{{this.track}}` re-runs on navigation. */
  get routeInfo(): RouteInfo | undefined {
    return this.nav.routeInfo;
  }

  install = modifier((el: HTMLIonTabBarElement) => {
    this.el = el;
    TAB_BARS.set(el, this);
    // Basic tabs: core `ion-tabs` sets `selectedTab` itself; keep our idea of the active tab in step.
    const onChanged = (event: Event) => {
      if (event.target !== el || this.hasRouterOutlet) return;
      this.activeTab = (event as CustomEvent<{ tab: string }>).detail.tab;
    };
    el.addEventListener('ionTabBarChanged', onChanged);
    this.observer = new MutationObserver(() => this.scheduleSync());
    this.observer.observe(el, { childList: true, subtree: true });
    return () => {
      el.removeEventListener('ionTabBarChanged', onChanged);
      this.observer?.disconnect();
      this.observer = undefined;
    };
  });

  track = modifier(
    (_el: HTMLIonTabBarElement, [routeInfo]: [RouteInfo | undefined]) => {
      this.sync(routeInfo);
    },
  );

  private get tabsEl(): Element | null {
    return this.el?.closest('ion-tabs') ?? null;
  }

  private get hasRouterOutlet(): boolean {
    const tabs = this.tabsEl;
    return tabs ? inspectTabs(tabs).hasRouterOutlet : false;
  }

  private get buttons(): HTMLIonTabButtonElement[] {
    const el = this.el;
    if (!el) return [];
    return Array.from(el.querySelectorAll('ion-tab-button')).filter(
      (b) => b.closest('ion-tab-bar') === el,
    );
  }

  scheduleSync(): void {
    if (this.syncQueued) return;
    this.syncQueued = true;
    void Promise.resolve().then(() => {
      this.syncQueued = false;
      if (this.el) this.sync(this.nav.routeInfo);
    });
  }

  /** React: the constructor, `getDerivedStateFromProps` and `componentDidMount`. */
  private sync(routeInfoArg: RouteInfo | undefined): void {
    const el = this.el;
    if (!el) return;
    const routeInfo =
      routeInfoArg ??
      ({ pathname: window.location.pathname, search: '' } as RouteInfo);
    const hasRouterOutlet = this.hasRouterOutlet;
    const tabs = this.tabs;

    // Buttons whose `href` changed (or are new) start over.
    for (const button of this.buttons) {
      const tab = tabOf(button);
      if (tab === undefined) continue;
      // The arg, not the element: routed tabs write the URL each tab leads to onto the element.
      const registered = TAB_BUTTONS.get(button);
      const href = registered
        ? registered.href
        : (button.getAttribute('href') ?? undefined);
      const known = tabs.get(tab);
      const routeOptions = registered?.routerOptions;
      if (!known) {
        tabs.set(tab, {
          originalHref: href,
          currentHref: href,
          originalRouteOptions:
            href === routeInfo.pathname ? routeInfo.routeOptions : routeOptions,
          currentRouteOptions:
            href === routeInfo.pathname ? routeInfo.routeOptions : routeOptions,
        });
      } else if (known.originalHref !== href) {
        tabs.set(tab, {
          originalHref: href,
          currentHref: href,
          originalRouteOptions: routeOptions,
          currentRouteOptions: routeOptions,
        });
      }
    }

    const keys = Array.from(tabs.keys());
    let activeTab = keys.find((key) =>
      matchesTab(routeInfo.pathname, tabs.get(key)!.originalHref),
    );
    const prevActiveTab = this.activeTab;

    if (!hasRouterOutlet) {
      // Basic tabs or a standalone bar: History never changes, so keep the selected tab, else the first one.
      activeTab = prevActiveTab ?? activeTab ?? keys[0];
      if (activeTab !== undefined && el.selectedTab !== activeTab)
        el.selectedTab = activeTab;
      this.activeTab = activeTab;
      return;
    }

    if (activeTab && prevActiveTab && tabs.has(prevActiveTab)) {
      const prev = tabs.get(prevActiveTab)!;
      const location = (routeInfo.pathname || '') + (routeInfo.search || '');
      if (
        activeTab !== prevActiveTab ||
        prev.currentHref !== location ||
        prev.currentRouteOptions !== routeInfo.routeOptions
      ) {
        const active = tabs.get(activeTab)!;
        tabs.set(activeTab, {
          ...active,
          currentHref: routeInfo.pathname + (routeInfo.search || ''),
          currentRouteOptions: routeInfo.routeOptions,
        });
        if (routeInfo.routeAction === 'pop' && activeTab !== prevActiveTab) {
          // Going back across tabs: the tab we left goes back to its root.
          tabs.set(prevActiveTab, { ...prev, currentHref: prev.originalHref });
        }
      }
    }

    if (activeTab) this.nav.setCurrentTab(activeTab, routeInfo);
    this.activeTab = activeTab;
    el.selectedTab = activeTab;
    if (activeTab) this.setActiveTabOnContext(activeTab);

    // React clones each button with the URL it leads to.
    for (const button of this.buttons) {
      const tab = tabOf(button);
      if (tab === undefined) continue;
      const urls = tabs.get(tab);
      const href =
        tab === activeTab
          ? (routeInfo.pathname || '') + (routeInfo.search || '')
          : urls?.currentHref;
      if (href !== undefined && button.href !== href) button.href = href;
    }
  }

  private setActiveTabOnContext(tab: string): void {
    const tabsEl = this.tabsEl;
    if (tabsEl) TABS.get(tabsEl)?.setActiveTab(tab);
  }

  selectTab(tab: string): boolean {
    const urls = this.tabs.get(tab);
    if (!urls) return false;
    this.onTabButtonClick(
      new CustomEvent('ionTabButtonClick', {
        detail: {
          href: urls.currentHref,
          tab,
          selected: tab === this.activeTab,
          routeOptions: undefined,
        },
      }),
    );
    return true;
  }

  onTabButtonClick(
    event: CustomEvent<TabButtonClickDetail>,
    onClick?: (event: CustomEvent) => void,
  ): void {
    const { tab } = event.detail;
    if (!this.tabs.has(tab) && this.el) this.sync(this.nav.routeInfo);
    const tapped = this.tabs.get(tab) ?? {
      originalHref: event.detail.href,
      currentHref: event.detail.href,
    };
    const hasRouterOutlet = this.hasRouterOutlet;
    // Without a router outlet the tabs do not navigate, so the URL must not change.
    const currentHref = hasRouterOutlet ? event.detail.href : '';
    const prevActiveTab = this.activeTab;

    onClick?.(event);

    if (prevActiveTab === tab) {
      // Clicking the active tab goes back to its root.
      if (
        hasRouterOutlet &&
        tapped.originalHref !== undefined &&
        tapped.originalHref !== currentHref
      ) {
        this.nav.resetTab(
          tab,
          tapped.originalHref,
          tapped.originalRouteOptions,
        );
      }
      return;
    }

    const tabsEl = this.tabsEl;
    const tabsHandle = tabsEl ? TABS.get(tabsEl) : undefined;
    const onWillChange =
      tabsHandle?.onIonTabsWillChange ?? this.args.onIonTabsWillChange;
    const onDidChange =
      tabsHandle?.onIonTabsDidChange ?? this.args.onIonTabsDidChange;
    onWillChange?.(new CustomEvent('ionTabWillChange', { detail: { tab } }));
    onDidChange?.(new CustomEvent('ionTabDidChange', { detail: { tab } }));

    if (hasRouterOutlet) {
      this.setActiveTabOnContext(tab);
      this.nav.changeTab(tab, currentHref ?? '', event.detail.routeOptions);
    } else {
      this.activeTab = tab;
      if (this.el) this.el.selectedTab = tab;
    }
  }

  <template>
    <ion-tab-bar
      {{ionBind this.args skip=SKIP}}
      {{this.install}}
      {{this.track this.routeInfo}}
      ...attributes
    >{{yield}}</ion-tab-bar>
  </template>
}
