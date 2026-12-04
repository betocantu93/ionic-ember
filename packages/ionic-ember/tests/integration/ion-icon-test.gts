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

interface MutableConfig {
  get(key: string): unknown;
  set(key: string, value: unknown): void;
}

/** Core's global config (`window.Ionic.config`), which `?ionic:mode=` sets in the upstream app. */
function config(): MutableConfig {
  return (window as unknown as { Ionic: { config: MutableConfig } }).Ionic
    .config;
}

module('ion-icon | Icons', function (hooks) {
  setupRenderingTest(hooks);

  let mode: unknown;
  hooks.beforeEach(function () {
    mode = config().get('mode');
  });
  hooks.afterEach(function () {
    config().set('mode', mode);
  });

  test('should use ios svg', async function (this: RenderingTestContext, assert) {
    config().set('mode', 'ios'); // /icons?ionic:mode=ios
    await render(
      <template>
        <IonIcon id="customSvg" @ios={{iosSvg}} @md={{mdSvg}} />
      </template>,
    );
    const el = await svgOf(this.element);
    assert.dom(el).hasClass('ios').hasClass('apple');
  });

  test('should use md svg', async function (this: RenderingTestContext, assert) {
    config().set('mode', 'md'); // /icons?ionic:mode=md
    await render(
      <template>
        <IonIcon id="customSvg" @ios={{iosSvg}} @md={{mdSvg}} />
      </template>,
    );
    const el = await svgOf(this.element);
    assert.dom(el).hasClass('md').hasClass('android');
  });

  test('should use fallback md svg', async function (this: RenderingTestContext, assert) {
    config().set('mode', undefined); // /icons: no mode configured
    await render(
      <template>
        <IonIcon id="customSvg" @ios={{iosSvg}} @md={{mdSvg}} />
      </template>,
    );
    const el = await svgOf(this.element);
    assert.dom(el).hasClass('md').hasClass('android');
  });

  test('@mode overrides the global mode', async function (this: RenderingTestContext, assert) {
    config().set('mode', 'md');
    await render(
      <template>
        <IonIcon id="customSvg" @mode="ios" @ios={{iosSvg}} @md={{mdSvg}} />
      </template>,
    );
    const ios = await svgOf(this.element);
    assert.dom(ios).hasClass('ios');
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
