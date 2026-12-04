import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { schedule } from '@ember/runloop';
import { isDestroying } from '@ember/destroyable';
import { modifier } from 'ember-modifier';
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

/** A `routerLink` that starts with neither `/` nor a scheme. */
function isRelative(to: string): boolean {
  return !/^(\/|[a-z][a-z\d+.-]*:)/i.test(to);
}

/**
 * Shared logic of @ionic/react's `createRoutingComponent`: `@routerLink` (or Ember's `@route`) becomes the element's
 * `href`, and a plain click navigates through the Ionic router instead of reloading the page.
 *
 * A relative `@routerLink` (`page-a`, `../list`) resolves the way React Router's `<Link>` does, against the route
 * the element is rendered in, so its `href` is known once the element is in the DOM.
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

  @tracked private linkElement: Element | undefined;

  /** Templates put this on their element: a relative `@routerLink` needs to know where it is rendered. */
  link = modifier((el: Element) => {
    const to = (this.args as HrefArgs).routerLink;
    if (to === undefined || !isRelative(to)) return;
    // The href depends on the element: set it after this render, not during it.
    schedule('afterRender', () => {
      if (!isDestroying(this)) this.linkElement = el;
    });
  });

  get navTarget(): string | undefined {
    return this.navTargetFrom(this.linkElement);
  }

  private navTargetFrom(el: Element | undefined): string | undefined {
    const a = this.args as HrefArgs;
    if (a.routerLink !== undefined) {
      if (!isRelative(a.routerLink)) return a.routerLink;
      const ctx = getNavContext(this);
      if (!ctx.resolveRelative) return a.routerLink;
      return el ? ctx.resolveRelative(a.routerLink, el) : undefined;
    }
    if (a.route !== undefined) {
      return getNavContext(this).resolveHref({
        route: a.route,
        models: a.models ?? (a.model !== undefined ? [a.model] : []),
        query: a.query,
      });
    }
    return undefined;
  }

  /** `@href` as given; a router target as the browser's URL for it (navigation itself uses the app URL). */
  get href(): string | undefined {
    const a = this.args as HrefArgs;
    if (a.href !== undefined) return a.href;
    const target = this.navTarget;
    if (target === undefined) return undefined;
    const format = getNavContext(this).formatHref;
    return format ? format(target) : target;
  }

  @action
  onClick(event: MouseEvent): void {
    const target = this.navTargetFrom(event.currentTarget as Element);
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
