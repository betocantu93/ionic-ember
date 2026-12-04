import Route from '@ember/routing/route';

export default class BrokenRoute extends Route {
  model() {
    return Promise.reject(new Error('broken model failed'));
  }
}
