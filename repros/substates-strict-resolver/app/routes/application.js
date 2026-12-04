import Route from '@ember/routing/route';
import { service } from '@ember/service';

/**
 * Records what the router service lets an app observe, so the test can show that entering a substate is not one of
 * those things: `routeWillChange` / `routeDidChange` and `currentRouteName` never mention `slow_loading`.
 */
export default class ApplicationRoute extends Route {
  @service router;

  constructor(owner, args) {
    super(owner, args);
    window.__router = this.router;
    window.__routerEvents = [];
    for (const name of ['routeWillChange', 'routeDidChange']) {
      this.router.on(name, (transition) =>
        window.__routerEvents.push({
          event: name,
          to: transition.to?.name ?? null,
          isIntermediate: Boolean(transition.isIntermediate),
          currentRouteName: this.router.currentRouteName,
        }),
      );
    }
  }
}
