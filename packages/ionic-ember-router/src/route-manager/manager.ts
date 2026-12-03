/**
 * Strategy A (DESIGN 9.10): a route manager for `IonRoute` that is the classic manager plus a report of what each
 * entered level renders. Every hook is the classic manager's; the bucket is the classic bucket (so Ember's
 * `instanceof ClassicRouteBucket` checks for query params and substates keep passing) and `createRoute` records the
 * classic manager on the route instance (`associateRouteManagement`), so `route.refresh()` and the query param
 * actions talk to the classic manager directly. See docs/ROUTE-MANAGER-SPIKE.md.
 */
import { getEngineParent } from '@ember/engine';
import type EngineInstance from '@ember/engine/instance';
import {
  classicRouteHasTemplate,
  type ClassicBucketLike,
  type ClassicManagerLike,
  type ClassicStateLike,
  type RouteCapabilitiesLike,
} from '../private/route-manager.ts';

/** What the manager knows about one entered level, by full route name. */
export interface LevelReport {
  /** Full route name (`tabs.tab1`; for an engine route, with its mount point). */
  readonly name: string;
  readonly bucket: object;
  /** The invokable `getInvokable` resolved to; `undefined` until it settles (it settles before `didEnter`). */
  readonly component: object | undefined;
  /** `false` for a route without a template (the classic invokable is then an implicit `<@outlet />`). */
  readonly hasTemplate: boolean;
  /** The resolved context (`internalRouteInfo.context` at `didEnter`). */
  readonly context: unknown;
  readonly controller: unknown;
  /** The route's owner: the engine instance for engine routes. */
  readonly owner: object;
  /**
   * The classic route wrapper (`getRouteWrapper()`): `<Wrapper @Component @context @bucket @outlet />`. Invoking it
   * instead of `component` would render under `owner` (it has the `hasSubOwner` capability), which is what engine
   * routes need; `IonRouterOutlet` does not do that yet (docs/ROUTE-MANAGER-SPIKE.md).
   */
  readonly wrapper: object;
}

interface InvokableEntry {
  promise: PromiseLike<object>;
  value?: object;
}

/** Reports per root owner: engine managers write into their application's map, keyed by full route name. */
const REPORTS = new WeakMap<object, Map<string, LevelReport>>();

function rootOwner(owner: object): object {
  let current = owner;
  for (;;) {
    const parent = getEngineParent(current as EngineInstance) as
      object | undefined;
    if (!parent) return current;
    current = parent;
  }
}

/** The levels the `IonRoute` managers of this application (and its engines) reported, by full route name. */
export function reportsFor(owner: object): Map<string, LevelReport> {
  const root = rootOwner(owner);
  let map = REPORTS.get(root);
  if (!map) {
    map = new Map();
    REPORTS.set(root, map);
  }
  return map;
}

export class IonRouteManager {
  readonly capabilities: RouteCapabilitiesLike;
  readonly classic: ClassicManagerLike;
  #reports: Map<string, LevelReport>;
  #invokables = new WeakMap<object, InvokableEntry>();
  #names = new WeakMap<object, string>();
  [method: string]: unknown;

  constructor(owner: object, classic: ClassicManagerLike) {
    this.classic = classic;
    // Same capabilities object shape: `hasClassicInterop(this)` must be true, or the router stops sending the
    // classic hooks (query params, substates, `getContext`, `redirect`...).
    this.capabilities = classic.capabilities;
    this.#reports = reportsFor(owner);
    // Forward every method we do not override. Bound to the classic manager: its methods read its private fields.
    const own = new Set(Object.getOwnPropertyNames(IonRouteManager.prototype));
    for (
      let proto: object | null = Object.getPrototypeOf(classic) as object;
      proto && proto !== Object.prototype;
      proto = Object.getPrototypeOf(proto) as object | null
    ) {
      for (const name of Object.getOwnPropertyNames(proto)) {
        if (name === 'constructor' || own.has(name) || name in this) continue;
        const value = (classic as Record<string, unknown>)[name];
        if (typeof value === 'function') {
          this[name] = (...args: unknown[]) =>
            (value as (...a: unknown[]) => unknown).apply(classic, args);
        }
      }
    }
  }

  willEnter(bucket: object, state: ClassicStateLike): void {
    this.classic.willEnter(bucket, state);
    // The controller exists now (`_initController`), and the classic invokable of an .hbs template closes over it.
    // Starting here means the invokable has settled by `didEnter`, which runs after the model hooks.
    this.#invokable(bucket);
  }

  didEnter(bucket: object, state: ClassicStateLike): void {
    this.classic.didEnter(bucket, state);
    const info = state.internalRouteInfo;
    if (!info) return;
    const classicBucket = bucket as ClassicBucketLike;
    // Substates enter through `intermediateTransitionTo` without `willEnter`: their invokable starts here.
    const entry = this.#invokable(bucket);
    this.#names.set(bucket, info.name);
    this.#reports.set(info.name, {
      name: info.name,
      bucket,
      get component() {
        return entry.value;
      },
      hasTemplate: classicRouteHasTemplate(classicBucket),
      context: info.context,
      controller: classicBucket.controller,
      owner: classicBucket.owner,
      wrapper: this.classic.getRouteWrapper(),
    });
  }

  exit(bucket: object, state?: unknown): void {
    this.classic.exit(bucket, state);
    const name = this.#names.get(bucket);
    if (name && this.#reports.get(name)?.bucket === bucket)
      this.#reports.delete(name);
  }

  /** One invokable per bucket, shared by Ember's outlets (`invokableFor`) and `ManagerRouteSource`. */
  getInvokable(bucket: object): PromiseLike<object> {
    return this.#invokable(bucket).promise;
  }

  #invokable(bucket: object): InvokableEntry {
    let entry = this.#invokables.get(bucket);
    if (!entry) {
      const created: InvokableEntry = {
        promise: this.classic.getInvokable(bucket),
      };
      created.promise.then(
        (value) => {
          created.value = value;
        },
        () => {},
      );
      entry = created;
      this.#invokables.set(bucket, entry);
    }
    return entry;
  }
}
