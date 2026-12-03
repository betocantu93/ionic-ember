/**
 * Glimmer has no context API, so `IonTabs`, `IonTabBar` and `IonTabButton` find each other through the DOM:
 * each registers its element here, and the others look it up with `closest()` / `querySelector()` when they need
 * it (never at render time, so the install order of modifiers does not matter). This replaces @ionic/react's
 * `IonTabsContext.tabBarProps` and the cloned children of `IonTabBar`.
 */

export type TabsChangeHandler = (event: CustomEvent<{ tab: string }>) => void;

/** What `IonTabBar` needs from the `IonTabs` around it. */
export interface TabsHandle {
  readonly hasRouterOutlet: boolean;
  readonly onIonTabsWillChange?: TabsChangeHandler;
  readonly onIonTabsDidChange?: TabsChangeHandler;
  /** React: `tabBarRef.current.setActiveTabOnContext`. */
  setActiveTab(tab: string): void;
}

export interface TabButtonClickDetail {
  tab: string;
  href: string | undefined;
  selected?: boolean;
  routeOptions?: unknown;
}

/** What `IonTabButton` needs from the `IonTabBar` around it. */
export interface TabBarHandle {
  onTabButtonClick(
    event: CustomEvent<TabButtonClickDetail>,
    onClick?: (event: CustomEvent) => void,
  ): void;
  selectTab(tab: string): boolean;
  readonly activeTab: string | undefined;
  scheduleSync(): void;
}

/** What `IonTabBar` reads from each `IonTabButton`. */
export interface TabButtonHandle {
  readonly href: string | undefined;
  readonly routerOptions: unknown;
}

export const TABS = new WeakMap<Element, TabsHandle>();
export const TAB_BARS = new WeakMap<Element, TabBarHandle>();
export const TAB_BUTTONS = new WeakMap<Element, TabButtonHandle>();

/** Elements of `selector` that belong to `tabs` itself, not to a nested `ion-tabs`. */
function own(tabs: Element, selector: string): Element[] {
  return Array.from(tabs.querySelectorAll(selector)).filter(
    (el) => el.parentElement?.closest('ion-tabs') === tabs,
  );
}

/** Whether `tabs` has an `ion-router-outlet` (routed tabs) and whether it has `ion-tab`s (basic tabs). */
export function inspectTabs(tabs: Element): {
  hasRouterOutlet: boolean;
  hasTab: boolean;
} {
  return {
    hasRouterOutlet: own(tabs, 'ion-router-outlet').length > 0,
    hasTab: own(tabs, 'ion-tab').length > 0,
  };
}

export function tabOf(el: Element): string | undefined {
  const prop = (el as HTMLElement & { tab?: string }).tab;
  return prop ?? el.getAttribute('tab') ?? undefined;
}
