import Route from '@ember/routing/route';
import { service } from '@ember/service';
import type RouterService from '@ember/routing/router-service';

/** A route whose model is its own params: route templates read `@model.id` (React's `useParams`). */
export class ParamsRoute extends Route {
  model(params: Record<string, unknown>): Record<string, unknown> {
    return { ...params };
  }
}

/** React Router's `<Navigate to=... replace />` as an Ember redirect. */
export function redirectTo(target: string, ...models: unknown[]) {
  class RedirectRoute extends Route {
    @service('router') declare router: RouterService;
    beforeModel(): void {
      void this.router.replaceWith(target, ...(models as []));
    }
  }
  return RedirectRoute;
}

/** `<Navigate to=...>` without `replace`. */
export function transitionTo(target: string, ...models: unknown[]) {
  class RedirectRoute extends Route {
    @service('router') declare router: RouterService;
    beforeModel(): void {
      void this.router.transitionTo(target, ...(models as []));
    }
  }
  return RedirectRoute;
}
