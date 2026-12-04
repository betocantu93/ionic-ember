import Route from '@ember/routing/route';

export default class NavItemRoute extends Route {
  model(params: { id: string }) {
    return { id: params.id };
  }
}
