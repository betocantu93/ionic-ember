/**
 * Private Ember API for strategy A (DESIGN 9.10, 9.11): the Route Manager entry points of ember-source >= 7.5 and the
 * classic route manager, which is not exported publicly (V9). Kept out of `private/ember.ts` because the main entry
 * imports that module and must build on 7.4, where none of these modules exist.
 *
 * Everything here is behind `macroCondition(dependencySatisfies(...))`: on 7.4 the imports are removed at build
 * time and `routeManagerApi()` returns `undefined`.
 */
import Route from '@ember/routing/route';
import {
  macroCondition,
  dependencySatisfies,
  importSync,
} from '@embroider/macros';

/**
 * The part of the manager contract this package reads. Structural copies of the types in
 * `ember-source/types/stable/router_js/lib/route-manager.d.ts` (7.5.0-beta.4), because 7.4's types have none of them.
 */
export interface RouteCapabilitiesLike {
  classicInterop: boolean;
}

export interface InternalRouteInfoLike {
  name: string;
  context: unknown;
}

export interface ClassicStateLike {
  internalRouteInfo?: InternalRouteInfoLike;
  enter?: boolean;
}

export interface ClassicBucketLike {
  readonly route: {
    routeName: string;
    templateName?: string | null;
  };
  readonly controller: unknown;
  readonly owner: object;
}

/** `RouteManagerWithClassicInterop` as far as the proxy calls it; every other member is forwarded untyped. */
export interface ClassicManagerLike {
  capabilities: RouteCapabilitiesLike;
  willEnter(bucket: object, state: ClassicStateLike): void;
  didEnter(bucket: object, state: ClassicStateLike): void;
  exit(bucket: object, state?: unknown): void;
  getInvokable(bucket: object): PromiseLike<object>;
  getRouteWrapper(): object;
  [method: string]: unknown;
}

export type RouteManagerFactory = (owner: object) => object;

export interface RouteManagerApi {
  setRouteManager(factory: RouteManagerFactory, definition: object): object;
  /** The factory registered for `definition` (prototype chain walk). Private: not re-exported by `@ember/routing`. */
  getRouteManager(definition: object): RouteManagerFactory | undefined;
  /** The factory Ember registered on `Route`: `owner => new ClassicRouteManager(owner)`. */
  classicFactory: RouteManagerFactory;
}

let api: RouteManagerApi | null | undefined;

/** The Route Manager API, or `undefined` when ember-source has none (7.4) or its shape is not the expected one. */
export function routeManagerApi(): RouteManagerApi | undefined {
  if (api !== undefined) return api ?? undefined;
  api = null;
  if (macroCondition(dependencySatisfies('ember-source', '>=7.5.0-beta.0'))) {
    const routing = importSync('@ember/routing') as {
      setRouteManager?: RouteManagerApi['setRouteManager'];
    };
    const registry = importSync(
      '@ember/-internals/routing/route-managers/registry',
    ) as { getRouteManager?: RouteManagerApi['getRouteManager'] };
    const { setRouteManager } = routing;
    const { getRouteManager } = registry;
    const classicFactory = getRouteManager?.(Route);
    if (setRouteManager && getRouteManager && classicFactory) {
      api = { setRouteManager, getRouteManager, classicFactory };
    }
  }
  return api ?? undefined;
}

/**
 * Whether a route template of a classic route exists, by the rule `buildClassicInvokable` uses
 * (`template:` + `templateName || routeName`). Without one the classic invokable is the implicit `<@outlet />`,
 * which an `IonRouterOutlet` does not render (the level is skipped, as in strategy B).
 */
export function classicRouteHasTemplate(bucket: ClassicBucketLike): boolean {
  const owner = bucket.owner as { lookup(name: string): unknown };
  const name = bucket.route.templateName || bucket.route.routeName;
  return Boolean(owner.lookup(`template:${name}`));
}
