import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render, waitUntil } from '@ember/test-helpers';
import IonIcon from '#src/components/ion-icon.gts';

const svg = (cls: string) =>
  `data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" class="${cls}" viewBox="0 0 512 512"><circle cx="256" cy="256" r="200"/></svg>`;
const iosSvg = svg('ios apple');
const mdSvg = svg('md android');

async function svgOf(root: ParentNode): Promise<SVGElement> {
  const el = root.querySelector('#customSvg')!;
  await waitUntil(() => el.shadowRoot?.querySelector('svg'), { timeout: 5000 });
  return el.shadowRoot!.querySelector('svg')!;
}

module('Integration | IonIcon | Icons', function (hooks) {
  setupRenderingTest(hooks);

  test('should use ios svg', async function (this: RenderingTestContext, assert) {
    await render(<template><IonIcon id="customSvg" @mode="ios" @ios={{iosSvg}} @md={{mdSvg}} /></template>);
    const el = await svgOf(this.element);
    assert.dom(el).hasClass('ios').hasClass('apple');
  });

  test('should use md svg', async function (this: RenderingTestContext, assert) {
    await render(<template><IonIcon id="customSvg" @mode="md" @ios={{iosSvg}} @md={{mdSvg}} /></template>);
    const el = await svgOf(this.element);
    assert.dom(el).hasClass('md').hasClass('android');
  });

  test('should use fallback md svg', async function (this: RenderingTestContext, assert) {
    // test-helper configures mode: 'md'; no @mode given.
    await render(<template><IonIcon id="customSvg" @ios={{iosSvg}} @md={{mdSvg}} /></template>);
    const el = await svgOf(this.element);
    assert.dom(el).hasClass('md').hasClass('android');
  });

  test('@name warns that icons are imported from ionicons/icons', async function (assert) {
    const original = console.warn;
    const warnings: string[] = [];
    console.warn = (msg: string) => warnings.push(msg);
    try {
      await render(<template><IonIcon @name="heart" /></template>);
    } finally {
      console.warn = original;
    }
    assert.true(warnings.some((w) => w.includes('ionicons/icons')));
  });
});
