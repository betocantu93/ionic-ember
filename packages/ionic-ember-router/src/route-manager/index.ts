/**
 * `ionic-ember-router/route-manager`: strategy A (DESIGN 9.10), experimental, Ember >= 7.5 (Route Manager, RFC 1169).
 * Not imported by the main entry. On Ember 7.4 this module loads, `IonRoute` is a plain `Route`,
 * `installIonRouteManager()` returns `false` and `ManagerRouteSource` behaves exactly like `LookupRouteSource`.
 *
 * ```ts
 * // app/instance-initializers/ionic.ts
 * import { setupIonicRouter } from 'ionic-ember-router';
 * import { installIonRouteManager, ManagerRouteSource } from 'ionic-ember-router/route-manager';
 * installIonRouteManager();
 * export function initialize(owner) {
 *   setupIonicRouter(owner, { source: new ManagerRouteSource(owner) });
 * }
 * // app/routes/item.ts
 * export default class ItemRoute extends IonRoute { model(params) { ... } }
 * ```
 */
import Route from '@ember/routing/route';
import type Owner from '@ember/owner';
import { LookupRouteSource } from '../sources/lookup.ts';
import type { EmberRouteInfoLike } from '../sources/source.ts';
import type { ResolvedLevel } from '../core/route-info.ts';
import {
  routeManagerApi,
  type ClassicManagerLike,
} from '../private/route-manager.ts';
import { IonRouteManager, reportsFor, type LevelReport } from './manager.ts';

export { IonRouteManager, type LevelReport };

/** Routes that extend this class are driven by `IonRouteManager` once `installIonRouteManager()` ran. */
export class IonRoute<Model = unknown> extends Route<Model> {}

let installed = false;

/** Whether this Ember has the Route Manager API and the classic manager can be reached (ember-source >= 7.5). */
export function isRouteManagerSupported(): boolean {
  return routeManagerApi() !== undefined;
}

/**
 * Registers `IonRouteManager` for `IonRoute` and its subclasses. Idempotent. Call it before the router looks up a
 * route (module scope of an instance initializer is fine). Returns `false`, and changes nothing, on Ember without
 * the Route Manager API.
 */
export function installIonRouteManager(): boolean {
  if (installed) return true;
  const api = routeManagerApi();
  if (!api) return false;
  const { classicFactory } = api;
  api.setRouteManager(
    (owner) =>
      new IonRouteManager(owner, classicFactory(owner) as ClassicManagerLike),
    IonRoute,
  );
  installed = true;
  return true;
}

/**
 * A `RouteSource` that uses what `IonRouteManager` reported for levels whose route extends `IonRoute` (invokable,
 * context, controller, owner) and falls back to `LookupRouteSource` for every other level, so an app can move
 * route by route.
 */
export class ManagerRouteSource extends LookupRouteSource {
  #owner: Owner;

  constructor(
    owner: Owner,
    urlFor?: (name: string, params: unknown[]) => string,
  ) {
    super(
      owner,
      urlFor ??
        ((name, models) =>
          owner.lookup('service:router').urlFor(name, ...models)),
    );
    this.#owner = owner;
  }

  /** The report for one level, if its route is an `IonRoute` that the manager saw enter. */
  reportFor(name: string): LevelReport | undefined {
    return reportsFor(this.#owner).get(name);
  }

  protected override renderedLevel(
    info: EmberRouteInfoLike,
  ):
    | Pick<ResolvedLevel, 'component' | 'model' | 'controller' | 'owner'>
    | undefined {
    const report = this.reportFor(info.name);
    if (!report || !report.component) return super.renderedLevel(info);
    if (!report.hasTemplate) return undefined;
    return {
      component: report.component,
      model: report.context,
      controller: report.controller,
      owner: report.owner,
    };
  }
}
