import Component from '@glimmer/component';
import { action } from '@ember/object';
import { getNavContext } from '../../nav/nav-context.ts';
import type { HrefArgs } from '../../nav/types.ts';

const ROUTING_ARGS = new Set([
  'routerLink',
  'routerDirection',
  'routerOptions',
  'routerAnimation',
  'route',
  'model',
  'models',
  'query',
  'href',
]);

/**
 * Shared logic of @ionic/react's `createRoutingComponent`: `@routerLink` (or Ember's `@route`) becomes the element's
 * `href`, and a plain click navigates through the Ionic router instead of reloading the page.
 */
export default class RoutingComponent<
  S extends { Args: HrefArgs },
> extends Component<S> {
  /** Args forwarded to the element through `ionBind` (everything but the routing args, plus the computed href). */
  get bound(): Record<string, unknown> {
    const out: Record<string, unknown> = {};
    const args = this.args as Record<string, unknown>;
    for (const key of Object.keys(args)) {
      if (!ROUTING_ARGS.has(key)) out[key] = args[key];
    }
    const href = this.href;
    if (href !== undefined) out['href'] = href;
    return out;
  }

  get navTarget(): string | undefined {
    const a = this.args as HrefArgs;
    if (a.routerLink !== undefined) return a.routerLink;
    if (a.route !== undefined) {
      return getNavContext(this).resolveHref({
        route: a.route,
        models: a.models ?? (a.model !== undefined ? [a.model] : []),
        query: a.query,
      });
    }
    return undefined;
  }

  get href(): string | undefined {
    return (this.args as HrefArgs).href ?? this.navTarget;
  }

  @action
  onClick(event: MouseEvent): void {
    const target = this.navTarget;
    if (target === undefined) return;
    if (event.defaultPrevented) return;
    if (event.metaKey || event.ctrlKey || event.shiftKey) return;
    event.preventDefault();
    const a = this.args as HrefArgs;
    getNavContext(this).navigate(
      target,
      a.routerDirection,
      undefined,
      a.routerAnimation,
      a.routerOptions,
    );
  }
}
