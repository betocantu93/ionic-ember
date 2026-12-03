/**
 * Strategy B (DESIGN 9.9): route templates and controllers by container lookup, models from
 * `RouteInfoWithAttributes.attributes`.
 */
import type Owner from '@ember/owner';
import type { ResolvedLevel } from '../core/route-info.ts';
import { lookupRoute, lookupRouteTemplate } from '../private/ember.ts';
import type { EmberRouteInfoLike, RouteSource } from './source.ts';

export function chainOf(to: EmberRouteInfoLike): EmberRouteInfoLike[] {
  const chain: EmberRouteInfoLike[] = [];
  for (let info: EmberRouteInfoLike | null = to; info; info = info.parent)
    chain.unshift(info);
  return chain;
}

/** A level's own dynamic segment values. */
export function ownParams(info: EmberRouteInfoLike): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const name of info.paramNames ?? []) out[name] = info.params?.[name];
  return out;
}

export class LookupRouteSource implements RouteSource {
  #owner: Owner;
  #urlFor: (name: string, params: unknown[]) => string;

  constructor(
    owner: Owner,
    urlFor: (name: string, params: unknown[]) => string,
  ) {
    this.#owner = owner;
    this.#urlFor = urlFor;
  }

  resolve(to: EmberRouteInfoLike): ResolvedLevel[] {
    const chain = chainOf(to);
    const levels: ResolvedLevel[] = [];
    const models: unknown[] = [];
    const routePathnames = ['/'];
    chain.forEach((info, index) => {
      const params = ownParams(info);
      for (const name of info.paramNames ?? []) models.push(params[name]);
      if (info.name === 'application') return;
      let pathname = '';
      try {
        pathname = this.#urlFor(info.name, [...models]);
      } catch {
        // A route whose URL needs models we cannot pass as plain values: the prefix is informational only.
      }
      if (pathname && pathname !== routePathnames[routePathnames.length - 1])
        routePathnames.push(pathname);
      const rendered = this.renderedLevel(info);
      if (!rendered) return;
      levels.push({
        name: info.name,
        paramValues: params,
        pathname,
        routePathnames: [...routePathnames],
        ...rendered,
        isLeaf: index === chain.length - 1,
      });
    });
    return levels;
  }

  /**
   * What one level renders, or `undefined` for a level without a route template (its children render in the
   * parent's outlet). Strategy A overrides this for levels its route manager reported.
   */
  protected renderedLevel(
    info: EmberRouteInfoLike,
  ):
    | Pick<ResolvedLevel, 'component' | 'model' | 'controller' | 'owner'>
    | undefined {
    const route = lookupRoute(this.#owner, info.name);
    const component = lookupRouteTemplate(this.#owner, info.name, route);
    if (!component) return undefined;
    return {
      component,
      model: info.attributes,
      controller: route?.controller,
      owner: this.#owner,
    };
  }
}
