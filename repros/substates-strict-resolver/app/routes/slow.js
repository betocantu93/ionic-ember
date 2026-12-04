import Route from '@ember/routing/route';

/** Resolves when the test calls `window.__releaseSlow()`, so the loading state lasts as long as the test needs. */
export default class SlowRoute extends Route {
  model() {
    return new Promise((resolve) => {
      window.__releaseSlow = () => resolve({ message: 'slow model loaded' });
    });
  }
}
