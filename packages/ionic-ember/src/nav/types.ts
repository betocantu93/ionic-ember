import type { AnimationBuilder, RouterDirection } from '@ionic/core/components';

export type { RouterDirection };
export type RouteAction = 'push' | 'replace' | 'pop';

export interface RouterOptions {
  as?: string;
  unmount?: boolean;
}

/** Union of @ionic/react's and @ionic/vue's `RouteInfo`. `routeName` is the Ember leaf route name. */
export interface RouteInfo<TOptions = unknown> {
  id: string;
  pathname: string;
  search: string;
  params?: Record<string, unknown>;
  routeAction?: RouteAction;
  routeDirection?: RouterDirection | 'none';
  routeAnimation?: AnimationBuilder;
  routeOptions?: TOptions;
  lastPathname?: string;
  prevRouteLastPathname?: string;
  pushedByRoute?: string;
  tab?: string;
  position?: number;
  delta?: number;
  routeName?: string;
}

/** A link target given as an Ember route name instead of a URL. */
export interface RouteTarget {
  route: string;
  models?: unknown[];
  query?: Record<string, unknown>;
}

/** Extra args of the routing components (React: `HrefProps`). */
export interface HrefArgs {
  href?: string;
  routerLink?: string;
  routerDirection?: RouterDirection | 'none';
  routerOptions?: RouterOptions;
  routerAnimation?: AnimationBuilder;
  /** Ember addition: link by route name. */
  route?: string;
  model?: unknown;
  models?: unknown[];
  query?: Record<string, unknown>;
}

/** Same members as @ionic/react's `UseIonRouterResult`, plus @ionic/vue's `replace`, `navigate`, `back`, `forward`. */
export interface IonRouterApi {
  readonly routeInfo: RouteInfo;
  push(
    to: string | RouteTarget,
    direction?: RouterDirection | 'none',
    action?: RouteAction,
    options?: RouterOptions,
    animation?: AnimationBuilder,
  ): void;
  replace(to: string | RouteTarget, animation?: AnimationBuilder): void;
  navigate(
    to: string | RouteTarget,
    direction?: RouterDirection | 'none',
    action?: RouteAction,
    animation?: AnimationBuilder,
  ): void;
  goBack(animation?: AnimationBuilder): void;
  back(animation?: AnimationBuilder): void;
  forward(animation?: AnimationBuilder): void;
  navigateRoot(to: string | RouteTarget, animation?: AnimationBuilder): void;
  canGoBack(deep?: number): boolean;
  nativeBack(): void;
}
