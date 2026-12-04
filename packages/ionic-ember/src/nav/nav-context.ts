import { getOwner } from '@ember/owner';
import type { AnimationBuilder, RouterDirection } from '@ionic/core/components';
import type {
  IonRouterApi,
  RouteAction,
  RouteInfo,
  RouteTarget,
  RouterOptions,
} from './types.ts';

/**
 * What @ionic/react passes through `NavContext` + `IonRouterContext` + `StackContext`. Glimmer has no context, so
 * implementations are registered per owner; `ionic-ember-router` registers one for the application.
 */
export interface NavContextState {
  hasIonicRouter(): boolean;
  readonly routeInfo: RouteInfo | undefined;
  navigate(
    path: string,
    direction?: RouterDirection | 'none',
    action?: RouteAction,
    animation?: AnimationBuilder,
    options?: RouterOptions,
    tab?: string,
  ): void;
  goBack(defaultHref?: string | RouteInfo, animation?: AnimationBuilder): void;
  setCurrentTab(tab: string, routeInfo: RouteInfo): void;
  changeTab(tab: string, path: string, routeOptions?: unknown): void;
  resetTab(
    tab: string,
    originalHref: string,
    originalRouteOptions?: unknown,
  ): void;
  /** Ember addition: route name + models + query → URL. */
  resolveHref(target: RouteTarget): string;
  /**
   * Ember addition: a relative `routerLink` (`page-a`, `../list`) → URL, resolved against the route `from` is
   * rendered in, as React Router's `<Link>` does. Without it, relative links are left to the browser.
   */
  resolveRelative?(to: string, from: Element): string;
  /**
   * Ember addition: app URL → the `href` the browser should show (Ember's location `formatURL`: the `rootURL`, and
   * `#` on the hash location), so opening a link in a new tab lands on the same page. Without it, the app URL.
   */
  formatHref?(url: string): string;
  /** Called by `IonPage` once its element is in the DOM. `null` when no routed outlet manages pages. */
  registerIonPage(page: HTMLElement): PageRegistration | null;
  /** Whether `page` is a page managed by a routed outlet (decides `ion-page-invisible` before first paint). */
  isInOutlet(page: HTMLElement): boolean;
  readonly router: IonRouterApi | null;
  /**
   * The routed outlet component. `IonRouterOutlet` from `ionic-ember` renders it when present, the way @ionic/react's
   * `IonRouterOutlet` renders the router's `StackManager` from context.
   */
  readonly routerOutlet?: unknown;
}

export interface PageRegistration {
  unregister(): void;
}

/** Same behavior as @ionic/react's default `NavContext` (no router): plain browser navigation. */
export const defaultNavContext: NavContextState = {
  hasIonicRouter: () => false,
  routeInfo: undefined,
  navigate(path: string) {
    if (typeof window !== 'undefined') window.location.pathname = path;
  },
  goBack(route?: string | RouteInfo) {
    if (typeof window === 'undefined') return;
    if (typeof route === 'string') window.location.pathname = route;
    else window.history.back();
  },
  setCurrentTab: () => undefined,
  changeTab(_tab: string, path: string) {
    if (typeof window !== 'undefined') window.location.pathname = path;
  },
  resetTab(_tab: string, path: string) {
    if (typeof window !== 'undefined') window.location.pathname = path;
  },
  resolveHref(target: RouteTarget): string {
    throw new Error(
      `ionic-ember: cannot resolve @route="${target.route}" without ionic-ember-router. Use @routerLink with a URL.`,
    );
  },
  registerIonPage: () => null,
  isInOutlet: () => false,
  router: null,
};

const BY_OWNER = new WeakMap<object, NavContextState>();
let pageLevel: NavContextState | undefined;

/** Registers the navigation context for an owner. `null` registers a page-wide one (standalone mounts). */
export function setNavContext(
  owner: object | null,
  ctx: NavContextState | undefined,
): void {
  if (owner === null) {
    pageLevel = ctx;
    return;
  }
  if (ctx) BY_OWNER.set(owner, ctx);
  else BY_OWNER.delete(owner);
}

/** The context for `context`'s owner, else the page-wide one, else the default (no router). */
export function getNavContext(
  context: object | null | undefined,
): NavContextState {
  const owner = context ? (getOwner(context) as object | undefined) : undefined;
  return (owner && BY_OWNER.get(owner)) ?? pageLevel ?? defaultNavContext;
}

/** @ionic/react's `useIonRouter`. Throws without a router, like React outside `IonReactRouter`. */
export function useIonRouter(context: object): IonRouterApi {
  const router = getNavContext(context).router;
  if (!router) {
    throw new Error(
      'useIonRouter: no Ionic router. Add ionic-ember-router and render an <IonRouterOutlet> (setupIonicRouter).',
    );
  }
  return router;
}
