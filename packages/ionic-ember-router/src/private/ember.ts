/**
 * The only module that relies on Ember behavior that is not public API (DESIGN 9.11). Each use has a fallback or an
 * assertion that names what is missing, so an Ember upgrade fails loudly here instead of silently elsewhere.
 */
import type Owner from '@ember/owner';
import type Transition from '@ember/routing/transition';
import NoneLocation from '@ember/routing/none-location';

interface TransitionInternals {
  urlMethod?: string | null;
  isCausedByInitialTransition?: boolean;
  isCausedByAbortingTransition?: boolean;
  isCausedByAbortingReplaceTransition?: boolean;
  queryParamsOnly?: boolean;
}

/**
 * Whether a transition replaced the current history entry (`replaceWith`, or `transitionTo` of query params with
 * `replace: true`). Reads router_js's `urlMethod` and repeats the rule of its `updateURL`: a `replaceWith` that
 * redirects a push (`beforeModel() { this.router.replaceWith(...) }` during a link click) pushes the URL, it
 * does not replace the page the user was on. Without these fields, everything not staged by our API is a push.
 */
export function isReplace(transition: Transition | undefined): boolean {
  const t = transition as unknown as TransitionInternals | undefined;
  if (!t || !t.urlMethod) return false;
  if (t.isCausedByInitialTransition) return true;
  if (t.urlMethod !== 'replace') return false;
  return (
    !t.isCausedByAbortingTransition ||
    !!t.queryParamsOnly ||
    !!t.isCausedByAbortingReplaceTransition
  );
}

interface RouteLike {
  controller?: unknown;
  templateName?: string | null;
}

/** `route:<name>`: the route instance (Ember generates one for routes without a class). */
export function lookupRoute(owner: Owner, name: string): RouteLike | undefined {
  return owner.lookup(`route:${name}` as never) as RouteLike | undefined;
}

/**
 * The route template as an invokable component, by the resolver convention (`template:tabs/home` for `tabs.home`).
 * `undefined` for a route without a template (Ember renders an implicit `{{outlet}}` there; we skip the level).
 */
export function lookupRouteTemplate(
  owner: Owner,
  name: string,
  route?: RouteLike,
): object | undefined {
  const templateName = route?.templateName ?? name.replace(/\./g, '/');
  const template = owner.lookup(`template:${templateName}` as never) as
    object | undefined;
  if (!template) return undefined;
  if (
    typeof template === 'function' &&
    (template as { moduleName?: string }).moduleName !== undefined
  ) {
    // A TemplateFactory (loose .hbs route template) cannot be invoked as a component without private API.
    throw new Error(
      `ionic-ember-router: the template of route "${name}" is a loose .hbs template. Routes rendered in an ` +
        `<IonRouterOutlet> need a .gts/.gjs route template (a component).`,
    );
  }
  return template;
}

/** The location type the app's router uses: `history`, `hash`, `none` or a custom implementation name. */
export function locationType(router: unknown): string {
  const location = (router as { location?: unknown }).location;
  if (typeof location === 'string') return location;
  if (location instanceof NoneLocation) return 'none';
  const impl = (location as { implementation?: string } | undefined)
    ?.implementation;
  return impl ?? 'history';
}
