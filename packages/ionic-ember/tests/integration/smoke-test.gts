import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import PageTitleService from 'ember-page-title/services/page-title';
import IonApp from '#src/components/ion-app.gts';
import Application from '../../demo-app/templates/application.gts';
import { hydrated } from '../helpers/wait-for-ion.ts';

module('smoke', function (hooks) {
  setupRenderingTest(hooks);

  test('renders without crashing', async function (this: RenderingTestContext, assert) {
    // The demo app registers this service; the test app does not.
    this.owner.register('service:page-title', PageTitleService);

    await render(
      <template>
        <IonApp><Application /></IonApp>
      </template>,
    );

    assert.ok(this.element, 'rendered');
    const app = await hydrated(this.element.querySelector('ion-app'));
    assert.dom(app).hasClass('ion-page', 'core set up ion-app');
    assert.dom('h1', app).hasText('Welcome to ember!');
  });
});
