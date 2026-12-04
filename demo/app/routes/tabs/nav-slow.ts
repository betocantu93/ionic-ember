import Route from "@ember/routing/route";

/** Waits like a network request would. `templates/tabs/nav-slow-loading.gts` shows meanwhile. */
export default class NavSlowRoute extends Route {
  async model(params: { id: string }) {
    await new Promise((resolve) => setTimeout(resolve, 1200));
    return { id: params.id, loadedAt: new Date().toLocaleTimeString() };
  }
}
