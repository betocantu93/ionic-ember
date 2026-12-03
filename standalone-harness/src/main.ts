import '@ionic/core/css/ionic.bundle.css';
import { setupIonicEmber } from 'ionic-ember';
import { mountIonic, createIonicOwner } from 'ionic-ember/standalone';
import App from './app.gts';
import SecondMount from './badge.gts';
import Session from './session.ts';
import NavDemo from './nav-demo.gts';

setupIonicEmber({ mode: 'ios' });

const owner = createIonicOwner({ services: { session: Session } });

const nav = mountIonic(NavDemo, { into: document.querySelector('#nav')!, owner, args: { label: 'IonNav sin router' } });
const second = mountIonic(SecondMount, { into: document.querySelector('#second')!, owner });
const app = mountIonic(App, {
  into: document.querySelector('#app')!,
  owner,
  args: {
    title: 'Sin app de Ember',
    onDestroy: () => {
      app.destroy();
      second.destroy();
      nav.destroy();
      document.body.dataset['destroyed'] = 'true';
    },
  },
});

(window as unknown as { harness: unknown }).harness = { app, second, owner };
