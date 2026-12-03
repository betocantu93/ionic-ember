import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled, waitUntil } from '@ember/test-helpers';
import { renderComponent } from '@ember/renderer';
import { getOwner } from '@ember/owner';
import { defineCustomElement as defineButton } from '@ionic/core/components/ion-button.js';
import { initialize } from '@ionic/core/components';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';

initialize();
defineButton();

class Hello extends Component<{ Args: { name: string } }> {
  <template><p class="hello">Hola {{@name}}</p></template>
}

module('spike', function (hooks) {
  setupRenderingTest(hooks);

  test('ion-button hydrates', async function (this: RenderingTestContext, assert) {
    await render(<template><ion-button color="primary">Dale</ion-button></template>);
    const el = this.element.querySelector('ion-button')!;
    await waitUntil(() => el.classList.contains('hydrated'), { timeout: 5000 });
    assert.ok(el.shadowRoot, 'has shadow root');
    assert.dom(el).hasText('Dale');
  });

  test('renderComponent into foreign element with tracked args', async function (this: RenderingTestContext, assert) {
    const host = document.createElement('div');
    document.body.append(host);
    class State { @tracked name = 'mundo'; }
    const s = new State();
    const result = renderComponent(Hello, { into: host, owner: getOwner(this)!, args: { get name() { return s.name; } } });
    await settled();
    assert.strictEqual(host.textContent?.trim(), 'Hola mundo');
    s.name = 'pariente';
    await settled();
    assert.strictEqual(host.textContent?.trim(), 'Hola pariente');
    result.destroy();
    await settled();
    assert.strictEqual(host.textContent?.trim(), '', 'destroyed clears');
    host.remove();
  });
});
