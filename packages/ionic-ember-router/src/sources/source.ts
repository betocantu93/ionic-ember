import type { ResolvedLevel } from '../core/route-info.ts';

/** Ember's `RouteInfo` (or `RouteInfoWithAttributes`) as far as a source reads it. */
export interface EmberRouteInfoLike {
  name: string;
  paramNames: string[];
  params: Record<string, unknown> | undefined;
  parent: EmberRouteInfoLike | null;
  attributes?: unknown;
}

/** Turns the leaf of a transition into the levels that outlets render, root first (DESIGN 9.9 / 9.10). */
export interface RouteSource {
  resolve(to: EmberRouteInfoLike): ResolvedLevel[];
}
