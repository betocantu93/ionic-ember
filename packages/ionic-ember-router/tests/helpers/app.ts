import type { TestContext } from '@ember/test-helpers';
import EmberRouter from '@ember/routing/router';
import type Owner from '@ember/owner';
import type IonRouterService from '#src/services/ion-router.ts';

type MapFn = Parameters<typeof EmberRouter.map>[0];

/**
 * Registers a router with `location: 'none'`, the given map, and route templates / classes by name.
 *
 * `emberSubstates: false` makes Ember build no `<route>_loading` / `_error` routes, as with a resolver that does not
 * set `moduleBasedResolver` (ember-strict-application-resolver 0.1.1). It overrides the private
 * `EmberRouter#_hasModuleBasedResolver`, which `_buildDSL` reads; test-only.
 */
export function setupRoutes(
  context: TestContext,
  map: MapFn,
  registrations: Record<string, unknown>,
  { emberSubstates }: { emberSubstates?: boolean } = {},
): void {
  class TestRouter extends EmberRouter {
    location = 'none';
    rootURL = '/';
    _hasModuleBasedResolver(): boolean {
      return emberSubstates ?? true;
    }
  }
  TestRouter.map(map);
  const owner = context.owner as unknown as Owner & {
    unregister(name: string): void;
  };
  owner.unregister('router:main');
  owner.register('router:main', TestRouter);
  for (const [name, value] of Object.entries(registrations)) {
    owner.register(name as never, value as never);
  }
}

export function ionRouter(context: TestContext): IonRouterService {
  return context.owner.lookup('service:ion-router') as IonRouterService;
}

/** The `.ion-page` elements of the root outlet, in DOM order. */
export function pages(selector = 'ion-router-outlet'): HTMLElement[] {
  const outlet = document.querySelector(`#ember-testing ${selector}`);
  return outlet
    ? (Array.from(
        outlet.querySelectorAll(':scope > .ion-page'),
      ) as HTMLElement[])
    : [];
}

/** The page that is shown: neither hidden nor waiting to enter. */
export function visiblePages(selector = 'ion-router-outlet'): HTMLElement[] {
  return pages(selector).filter(
    (p) =>
      !p.classList.contains('ion-page-hidden') &&
      !p.classList.contains('ion-page-invisible'),
  );
}
