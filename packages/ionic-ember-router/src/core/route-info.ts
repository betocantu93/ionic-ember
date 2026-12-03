/**
 * Data types shared by the router core. No Ember imports (see eslint.config.mjs): `import type` from `ionic-ember`
 * is erased at build time.
 */
import type {
  AnimationBuilder,
  RouteAction,
  RouteInfo,
  RouterDirection,
} from 'ionic-ember';

export type { RouteAction, RouteInfo };

/** `RouterDirection` from core plus `'none'` (tab switches, replaces), as in @ionic/react and @ionic/vue. */
export type RouteDirection = RouterDirection | 'none';

/**
 * Params staged by the Ionic API (`push`, `goBack`, tab buttons...) for the next route change. Vue: `RouteParams`.
 * May carry a whole previous `RouteInfo` (spread in by `goBack`), in which case `id` is set and that entry is
 * reused instead of creating a new one.
 */
export interface RouteParams extends Partial<
  Omit<RouteInfo, 'routeAction' | 'routeDirection'>
> {
  routeAction: RouteAction;
  routeDirection: RouteDirection;
  routeAnimation?: AnimationBuilder;
  tab?: string;
  id?: string;
}

/** What the history adapter reports about the browser side of a navigation (Vue: `NavigationInformation`). */
export interface NavigationInformation {
  action?: RouteAction;
  direction?: RouteDirection;
  delta?: number;
}

/** The location a navigation ended on. `search` is `''` or starts with `?` (React's convention). */
export interface LocationLike {
  pathname: string;
  search: string;
  params?: Record<string, unknown>;
  /** Ember leaf route name. */
  routeName?: string;
}

/** One per Ember `RouteInfo` in the active chain, root first (DESIGN 9.4). */
export interface ResolvedLevel {
  /** Full route name, e.g. `'tabs.home.details'`. */
  name: string;
  /** This level's own dynamic segment values. */
  paramValues: Record<string, unknown>;
  /** URL prefix this level matches, e.g. `'/tabs/home'`. */
  pathname: string;
  /**
   * The URLs matched by this level and its ancestors, root first, one per level that adds to the URL (index and
   * `path: ''` routes add nothing). Relative `routerLink`s rendered in this level resolve against them.
   */
  routePathnames?: string[];
  /** Invokable route template. */
  component: object;
  model: unknown;
  controller: unknown;
  owner: object;
  /** Whether this is the leaf level of the chain. */
  isLeaf?: boolean;
}

/** Splits `'/a/b?x=1#h'` into `{ pathname: '/a/b', search: '?x=1', hash: '#h' }`. */
export function splitUrl(url: string): {
  pathname: string;
  search: string;
  hash: string;
} {
  const hashIndex = url.indexOf('#');
  const hash = hashIndex >= 0 ? url.slice(hashIndex) : '';
  const beforeHash = hashIndex >= 0 ? url.slice(0, hashIndex) : url;
  const queryIndex = beforeHash.indexOf('?');
  const pathname =
    queryIndex >= 0 ? beforeHash.slice(0, queryIndex) : beforeHash;
  const search =
    queryIndex >= 0 && queryIndex < beforeHash.length - 1
      ? beforeHash.slice(queryIndex)
      : '';
  return { pathname, search, hash };
}

const counters: Record<string, number> = {};

/** Vue's `generateId(type)`: a counter per type, as a string. */
export function generateId(type = 'main'): string {
  const id = (counters[type] ?? 0) + 1;
  counters[type] = id;
  return String(id);
}
