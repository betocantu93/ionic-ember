import Route from '@ember/routing/route';

export default class ItemRoute extends Route {
  model(params: { id: string }) {
    return { id: params.id };
  }
}
