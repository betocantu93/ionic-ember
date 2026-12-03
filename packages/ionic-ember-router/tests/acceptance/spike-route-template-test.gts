import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, currentURL, settled } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import EmberRouter from '@ember/routing/router';
import Route from '@ember/routing/route';
import { service } from '@ember/service';
import type RouterService from '@ember/routing/router-service';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { TOC } from '@ember/component/template-only';
import type { ComponentLike } from '@glint/template';

/**
 * Spike U4 (DESIGN.md §0): can an outlet replacement render route templates (gts components) directly,
 * outside {{outlet}}, keep two instances of the same route alive, and stay in sync with the router?
 */
class SpikeRouter extends EmberRouter {
  location = 'none';
  rootURL = '/';
}
SpikeRouter.map(function () {
  this.route('home', { path: '/' });
  this.route('item', { path: '/item/:id' });
});

class ItemRoute extends Route {
  model(params: { id: string }) {
    return { id: params.id, title: `Item ${params.id}` };
  }
}

const ItemTemplate: TOC<{ Args: { model: { id: string; title: string } } }> =
  <template>
    <div class="item-page" data-id={{@model.id}}>{{@model.title}}</div>
  </template>;
const HomeTemplate = <template>
  <div class="home-page">Home</div>
</template>;

interface View {
  key: string;
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  component: ComponentLike<any>;
  model: unknown;
  controller: unknown;
}

class Stack extends Component {
  @service declare router: RouterService;
  @tracked views: View[] = [];
  #list: View[] = [];

  constructor(owner: never, args: never) {
    super(owner, args);
    const sync = (to: RouterService['currentRoute'] | undefined) => {
      if (!to) return;
      const o = owner as unknown as { lookup(name: string): unknown };
      const route = o.lookup(`route:${to.name}`) as {
        controller: unknown;
        templateName?: string;
      };
      const template = o.lookup(
        `template:${route.templateName ?? to.name}`,
      ) as View['component'];
      const model = (to as unknown as { attributes: unknown }).attributes;
      const key = `${to.name}|${JSON.stringify(to.params)}`;
      if (!this.#list.find((v) => v.key === key)) {
        this.#list = [
          ...this.#list,
          { key, component: template, model, controller: route.controller },
        ];
        this.views = this.#list;
      }
    };
    // The first transition finished before the application template rendered this component.
    try {
      sync(this.router.currentRoute);
    } catch (e) {
      console.error(
        'SPIKE',
        (e as Error).message,
        (e as Error).stack?.split('\n').slice(0, 4).join(' | '),
      );
      throw e;
    }
    this.router.on('routeDidChange', (transition) => sync(transition.to));
  }

  <template>
    <div class="stack">
      {{#each this.views key="key" as |view|}}
        <view.component @model={{view.model}} @controller={{view.controller}} />
      {{/each}}
    </div>
  </template>
}

const ApplicationTemplate = <template><Stack /></template>;

module(
  'Acceptance | spike | route templates rendered outside {{outlet}}',
  function (hooks) {
    setupApplicationTest(hooks);

    hooks.beforeEach(function (this: TestContext) {
      (this.owner as unknown as { unregister(name: string): void }).unregister(
        'router:main',
      );
      this.owner.register('router:main', SpikeRouter);
      this.owner.register('route:item', ItemRoute);
      this.owner.register('template:application', ApplicationTemplate as never);
      this.owner.register('template:home', HomeTemplate as never);
      this.owner.register('template:item', ItemTemplate as never);
    });

    test('template:<route> is a component and can be invoked directly; same route twice stays alive', async function (assert) {
      await visit('/');
      assert.dom('.home-page').exists();
      await visit('/item/1');
      await visit('/item/2');
      await settled();
      assert.strictEqual(currentURL(), '/item/2');
      assert
        .dom('.item-page')
        .exists({ count: 2 }, 'both item views are alive');
      assert
        .dom('.item-page[data-id="1"]')
        .hasText('Item 1', '/item/1 keeps its own model');
      assert.dom('.item-page[data-id="2"]').hasText('Item 2');
      assert.dom('.home-page').exists('home is kept alive');
    });
  },
);
