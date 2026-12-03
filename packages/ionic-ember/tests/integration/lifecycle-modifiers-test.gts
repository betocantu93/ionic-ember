import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import IonNav from '#src/components/ion-nav.gts';
import { IonContent } from '#src/components/generated/index.ts';
import {
  onIonViewDidEnter,
  onIonViewDidLeave,
  onIonViewWillEnter,
  onIonViewWillLeave,
} from '#src/lifecycle/modifiers.ts';

class Log {
  events: string[] = [];
  destructors: string[] = [];
}

interface PageArgs {
  name: string;
  log: Log;
}

class LoggingPage extends Component<{ Args: PageArgs }> {
  record = (event: string) => () => {
    this.args.log.events.push(`${this.args.name}:${event}`);
    return () => this.args.log.destructors.push(`${this.args.name}:${event}`);
  };

  willEnter = this.record('willEnter');
  didEnter = this.record('didEnter');
  willLeave = this.record('willLeave');
  didLeave = this.record('didLeave');

  <template>
    <IonContent
      id="content-{{@name}}"
      {{onIonViewWillEnter this.willEnter}}
      {{onIonViewDidEnter this.didEnter}}
      {{onIonViewWillLeave this.willLeave}}
      {{onIonViewDidLeave this.didLeave}}
    >{{@name}}</IonContent>
  </template>
}

const setNav = modifier(
  (el: HTMLIonNavElement, [holder]: [{ nav?: HTMLIonNavElement }]) => {
    holder.nav = el;
  },
);

async function navIdle(nav: HTMLIonNavElement): Promise<void> {
  await waitUntil(
    () => nav.querySelectorAll('.ion-page-invisible').length === 0,
    { timeout: 5000 },
  );
  await settled();
}

module(
  'Integration | lifecycle modifiers inside IonNav pages',
  function (hooks) {
    setupRenderingTest(hooks);

    test('the four modifiers receive their page events, and returned destructors run on teardown', async function (this: RenderingTestContext, assert) {
      const log = new Log();
      const holder: { nav?: HTMLIonNavElement } = {};
      await render(<template><IonNav {{setNav holder}} /></template>);
      const nav = holder.nav!;
      await waitUntil(() => nav.classList.contains('hydrated'), {
        timeout: 5000,
      });

      await nav.setRoot(LoggingPage, { name: 'a', log });
      await navIdle(nav);
      assert.deepEqual(
        log.events,
        ['a:willEnter', 'a:didEnter'],
        'root page entered',
      );

      log.events.length = 0;
      await nav.push(LoggingPage, { name: 'b', log });
      await navIdle(nav);
      assert.deepEqual(
        [...log.events].sort(),
        ['a:didLeave', 'a:willLeave', 'b:didEnter', 'b:willEnter'],
        'push: the new page enters, the old one leaves',
      );
      assert.deepEqual(
        log.destructors,
        [],
        'no destructor while both pages are mounted',
      );

      log.events.length = 0;
      await nav.pop();
      await waitUntil(() => !document.querySelector('#content-b'), {
        timeout: 5000,
      });
      await navIdle(nav);
      assert.deepEqual(
        [...log.events].sort(),
        ['a:didEnter', 'a:willEnter', 'b:didLeave', 'b:willLeave'],
        'pop: events only reach the page they were fired on',
      );
      assert.deepEqual(
        [...log.destructors].sort(),
        ['b:didEnter', 'b:didLeave', 'b:willEnter', 'b:willLeave'],
        'the popped page ran the destructors its callbacks returned',
      );
    });
  },
);
