import Route from '@ember/routing/route';

/** Waits like a network request would; `?delay=` overrides the 1.2 s. */
export default class SlowRoute extends Route {
  async model(params: { id: string }) {
    const delay = Number(new URLSearchParams(location.search).get('delay') ?? 1200);
    await new Promise((resolve) => setTimeout(resolve, delay));
    return { id: params.id, loadedAt: new Date().toLocaleTimeString() };
  }
}
