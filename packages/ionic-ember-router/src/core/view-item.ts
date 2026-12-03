import { tracked } from '@glimmer/tracking';
import type { AnimationBuilder } from 'ionic-ember';
import { generateId, type ResolvedLevel } from './route-info.ts';

/**
 * Stable JSON: object keys sorted at every depth, `undefined` members dropped. `{ b: 1, a: '2' }` and
 * `{ a: '2', b: 1 }` give the same string.
 */
export function stableStringify(value: unknown): string {
  if (value === undefined) return 'undefined';
  if (value === null || typeof value !== 'object')
    return JSON.stringify(value) ?? `<${typeof value}>`;
  if (Array.isArray(value))
    return `[${value.map((v) => (v === undefined ? 'null' : stableStringify(v))).join(',')}]`;
  const obj = value as Record<string, unknown>;
  const members = Object.keys(obj)
    .filter((k) => obj[k] !== undefined)
    .sort()
    .map((k) => `${JSON.stringify(k)}:${stableStringify(obj[k])}`);
  return `{${members.join(',')}}`;
}

/** View identity (DESIGN 9.4.1): route name + the level's own dynamic segment values. Query params are not part of it. */
export function viewKey(
  name: string,
  paramValues: Record<string, unknown> | undefined,
): string {
  return `${name}|${stableStringify(paramValues ?? {})}`;
}

export interface ViewItemInit {
  outletId: string;
  level: ResolvedLevel;
  /** `RouteInfo.pathname` of the navigation that created the view (Vue's `viewItem.pathname`). */
  pathname: string;
  params?: Record<string, unknown>;
  ionPageElement?: HTMLElement;
}

/** One rendered route level in one outlet. Port of Vue's `ViewItem` with Ember's level in place of `matchedRoute`. */
export class ViewItem {
  readonly id: string;
  readonly outletId: string;
  readonly key: string;
  /** Component and controller are fixed at creation. */
  readonly level: ResolvedLevel;
  readonly pathname: string;
  params?: Record<string, unknown>;

  /** Refreshed when this view is the entering view again. */
  @tracked model: unknown;
  @tracked mount = false;

  ionPageElement?: HTMLElement;
  /** Whether an `IonPage` registered for this view. */
  ionRoute = false;
  routerAnimation?: AnimationBuilder;
  /** Runs once the view's `IonPage` registers (set by `setupViewItem`). */
  registerCallback?: () => void;
  /** A loading substate shown while the navigation's model hooks run; never a stack entry. */
  provisional = false;

  constructor(init: ViewItemInit) {
    this.id = generateId('viewItem');
    this.outletId = init.outletId;
    this.level = init.level;
    this.key = viewKey(init.level.name, init.level.paramValues);
    this.pathname = init.pathname;
    this.params = init.params;
    this.model = init.level.model;
    this.ionPageElement = init.ionPageElement;
  }

  /** Forget the page element; the view is re-created from scratch when mounted again. */
  reset(): void {
    this.mount = false;
    this.ionPageElement = undefined;
    this.ionRoute = false;
  }
}
