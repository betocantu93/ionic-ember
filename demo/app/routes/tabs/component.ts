import Route from "@ember/routing/route";
import { service } from "@ember/service";
import type RouterService from "@ember/routing/router-service";
import { demoNamed } from "../../demos/index.ts";

export default class ComponentRoute extends Route {
  @service declare router: RouterService;

  model(params: { name: string }) {
    const demo = demoNamed(params.name);
    if (!demo) this.router.replaceWith("tabs.components");
    return demo;
  }
}
