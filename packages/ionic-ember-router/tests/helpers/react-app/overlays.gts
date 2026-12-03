/** `react-router/test/base/src/pages/overlays` and `pages/modal-aria-hidden`. */
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import {
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButton,
  IonModal,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { redirectTo } from '../routes.ts';
import { NavigateButton } from './nav.gts';
import type { Feature } from './index.gts';

/** A `useState(false)` for `isOpen`. */
class Toggle {
  @tracked isOpen = false;
  open = (): void => {
    this.isOpen = true;
  };
  close = (): void => {
    this.isOpen = false;
  };
}

/** `Overlays.tsx`: no IonPage, a button and an inline modal whose buttons navigate. */
class Overlays extends Component {
  modal = new Toggle();
  <template>
    <IonButton id="openModal" {{on "click" this.modal.open}}>Open Modal</IonButton>
    <IonModal @isOpen={{this.modal.isOpen}} @onDidDismiss={{this.modal.close}}>
      <IonContent>
        <NavigateButton id="goBack" @delta={{-1}}>Go Back</NavigateButton>
        <NavigateButton
          id="replace"
          @to="/"
          @replace={{true}}
        >Replace</NavigateButton>
        <NavigateButton id="push" @to="/">Push</NavigateButton>
      </IonContent>
    </IonModal>
  </template>
}

/** `ModalIonPage.tsx` (FW-6444). */
class ModalIonPage extends Component {
  modal = new Toggle();
  <template>
    <IonPage data-pageid="modal-ionpage">
      <IonContent>
        <IonButton id="openModal" {{on "click" this.modal.open}}>Open Modal</IonButton>
        <NavigateButton id="push" @to="/">Push</NavigateButton>
        <IonModal
          @isOpen={{this.modal.isOpen}}
          @onDidDismiss={{this.modal.close}}
        >
          <IonPage data-pageid="modal-ionpage-content">
            <IonHeader><IonToolbar><IonTitle
                >Modal</IonTitle></IonToolbar></IonHeader>
            <IonContent>
              <IonButton
                id="closeModal"
                {{on "click" this.modal.close}}
              >Close</IonButton>
            </IonContent>
          </IonPage>
        </IonModal>
      </IonContent>
    </IonPage>
  </template>
}

/** `ModalRouterOutlet.tsx`: the child routes render in an outlet inside a modal. */
class ModalRouterOutlet extends Component {
  modal = new Toggle();
  ionPageModal = new Toggle();
  <template>
    <IonPage data-pageid="modal-outlet">
      <IonContent>
        <IonButton id="openModal" {{on "click" this.modal.open}}>Open Modal</IonButton>
        <IonButton
          id="openIonPageModal"
          {{on "click" this.ionPageModal.open}}
        >Open Modal (ionPage outlet)</IonButton>
        <IonModal
          @isOpen={{this.modal.isOpen}}
          @onDidDismiss={{this.modal.close}}
        >
          <IonRouterOutlet />
        </IonModal>
        <IonModal
          @isOpen={{this.ionPageModal.isOpen}}
          @onDidDismiss={{this.ionPageModal.close}}
        >
          <IonRouterOutlet @ionPage={{true}} />
        </IonModal>
      </IonContent>
    </IonPage>
  </template>
}

const ModalPageOne = <template>
  <IonPage data-pageid="modal-outlet-one">
    <IonContent>
      <IonButton id="goToTwo" @routerLink="/overlays/modal-outlet/two">Go to
        Page Two</IonButton>
    </IonContent>
  </IonPage>
</template>;

const ModalPageTwo = <template>
  <IonPage data-pageid="modal-outlet-two">
    <IonContent>
      <IonButton
        id="goBackToOne"
        @routerLink="/overlays/modal-outlet"
        @routerDirection="back"
      >Back to Page One</IonButton>
    </IonContent>
  </IonPage>
</template>;

export const overlays: Feature = {
  map() {
    // Three routes of the root outlet, as in `App.tsx`.
    this.route('overlays');
    this.route('overlays-modal-ionpage', { path: '/overlays/modal-ionpage' });
    this.route(
      'overlays-modal-outlet',
      { path: '/overlays/modal-outlet' },
      function () {
        this.route('two');
      },
    );
  },
  registrations: {
    'template:overlays': Overlays,
    'template:overlays-modal-ionpage': ModalIonPage,
    'template:overlays-modal-outlet': ModalRouterOutlet,
    'template:overlays-modal-outlet.index': ModalPageOne,
    'template:overlays-modal-outlet.two': ModalPageTwo,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// modal-aria-hidden
// ---------------------------------------------------------------------------------------------------------------

class PageA extends Component {
  modal = new Toggle();
  <template>
    <IonPage data-pageid="modal-page-a">
      <IonHeader><IonToolbar><IonTitle>Page A</IonTitle></IonToolbar></IonHeader>
      <IonContent>
        <IonButton id="openModal" {{on "click" this.modal.open}}>Open Modal</IonButton>
        <IonModal
          @isOpen={{this.modal.isOpen}}
          @onDidDismiss={{this.modal.close}}
        >
          <IonContent>
            {{! Navigates without dismissing the modal first. }}
            <NavigateButton
              id="navigateToB"
              @to="/modal-aria-hidden/section-b"
            >Navigate to Section B</NavigateButton>
          </IonContent>
        </IonModal>
      </IonContent>
    </IonPage>
  </template>
}

export const modalAriaHidden: Feature = {
  map() {
    this.route('modal-aria-hidden', function () {
      this.route('section-a', function () {});
      this.route('section-b', function () {});
    });
  },
  registrations: {
    'template:modal-aria-hidden': <template>
      <IonRouterOutlet id="modal-aria-hidden-root" />
    </template>,
    'route:modal-aria-hidden.index': redirectTo('/modal-aria-hidden/section-a'),
    'template:modal-aria-hidden.section-a': <template>
      <IonRouterOutlet @ionPage={{true}} id="section-a" />
    </template>,
    'template:modal-aria-hidden.section-a.index': PageA,
    'template:modal-aria-hidden.section-b': <template>
      <IonRouterOutlet @ionPage={{true}} id="section-b" />
    </template>,
    'template:modal-aria-hidden.section-b.index': <template>
      <IonPage data-pageid="modal-page-b">
        <IonHeader><IonToolbar><IonTitle>Page B</IonTitle></IonToolbar></IonHeader>
        <IonContent><p id="page-b-content">Page B Content</p></IonContent>
      </IonPage>
    </template>,
  },
};
