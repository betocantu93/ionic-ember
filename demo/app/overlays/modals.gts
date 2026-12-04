import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { getOwner } from '@ember/owner';
import type { OverlayEventDetail } from '@ionic/core/components';
import {
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
  IonNote,
  IonModal,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonButton,
  IonContent,
  IonInput,
  IonToggle,
  IonTextarea,
  IonDatetime,
  IonDatetimeButton,
  IonSearchbar,
  useIonModal,
  modalController,
  actionSheetController,
  EmberDelegate,
} from 'ionic-ember';
import type { UseIonModalResult } from 'ionic-ember';
import TripDetails from './trip-details.gts';
import ColorPicker from './color-picker.gts';
import type { Trip } from './trip-details.gts';
import type OverlayLogService from '../services/overlay-log.ts';

type DismissEvent = CustomEvent<OverlayEventDetail>;

interface Contact {
  name: string;
  email: string;
  favorite: boolean;
}

const PLACES = ['Coyoacán', 'Roma Norte', 'Condesa', 'Polanco', 'San Ángel', 'Juárez', 'Centro Histórico'];
const BREAKPOINTS = [0, 0.25, 0.5, 0.75, 1];
const COLORS = ['primary', 'secondary', 'tertiary', 'success', 'warning', 'danger'];

/** The `ion-modal` an event happened in (a button inside the modal's contents). */
function modalOf(event: Event): HTMLIonModalElement | null {
  return (event.target as HTMLElement).closest('ion-modal');
}

/**
 * The page a click happened in: an iOS card modal scales it back behind itself (`presentingElement`). Read when
 * opening, so nothing has to keep a reference to the page element.
 */
function pageOf(event: Event): HTMLElement | undefined {
  return (event.currentTarget as HTMLElement).closest<HTMLElement>('.ion-page') ?? undefined;
}

/** Every kind of IonModal: inline (`@isOpen`, `@trigger`), sheet, card, kept mounted, `canDismiss`, hook, controller. */
export default class ModalsSection extends Component {
  @service('overlay-log') declare log: OverlayLogService;

  // Inline modal with a form
  @tracked formOpen = false;
  @tracked name = '';
  @tracked email = '';
  @tracked favorite = false;
  @tracked contact: Contact | undefined;

  openForm = () => {
    this.name = this.contact?.name ?? '';
    this.email = this.contact?.email ?? '';
    this.favorite = this.contact?.favorite ?? false;
    this.formOpen = true;
  };

  setName = (value: unknown) => (this.name = String(value ?? ''));
  setEmail = (value: unknown) => (this.email = String(value ?? ''));
  setFavorite = (value: boolean | undefined) => (this.favorite = Boolean(value));

  /** Closes the modal with a role, and with the form's values when saving: they come back in `@onDidDismiss`. */
  closeForm = (role: 'cancel' | 'confirm', event: Event) => {
    const data: Contact | undefined =
      role === 'confirm' ? { name: this.name, email: this.email, favorite: this.favorite } : undefined;
    void modalOf(event)?.dismiss(data, role);
  };

  formDismissed = (event: DismissEvent) => {
    this.formOpen = false;
    const { data, role } = event.detail;
    if (role === 'confirm') this.contact = data as Contact;
    this.log.dismissed('IonModal form', event);
  };

  // Sheet modal (@trigger)
  @tracked place = 'Roma Norte';
  @tracked query = '';

  get places(): string[] {
    const q = this.query.toLowerCase();
    return q ? PLACES.filter((place) => place.toLowerCase().includes(q)) : PLACES;
  }

  setQuery = (value: unknown) => (this.query = String(value ?? ''));
  choosePlace = (place: string, event: Event) => void modalOf(event)?.dismiss(place, 'select');

  sheetDismissed = (event: DismissEvent) => {
    if (event.detail.role === 'select') this.place = event.detail.data as string;
    this.query = '';
    this.log.dismissed('IonModal sheet', event);
  };

  breakpointChanged = (event: CustomEvent<{ breakpoint: number }>) =>
    this.log.add('ionBreakpointDidChange', 'breakpoint', event.detail.breakpoint);

  // Card modal
  @tracked cardOpen = false;
  @tracked presentingElement: HTMLElement | undefined;
  openCard = (event: Event) => {
    this.presentingElement = pageOf(event);
    this.cardOpen = true;
  };
  closeCard = (event: Event) => void modalOf(event)?.dismiss(undefined, 'close');
  cardDismissed = (event: DismissEvent) => {
    this.cardOpen = false;
    this.log.dismissed('IonModal card', event);
  };

  // Kept mounted: the datetime has to exist for the datetime button before the modal opens
  @tracked when = '2026-12-24';
  setWhen = (value: unknown) => {
    if (typeof value === 'string') this.when = value;
  };
  datetimeDismissed = (event: DismissEvent) => this.log.dismissed('IonModal keepContentsMounted', event);

  // canDismiss
  @tracked noteOpen = false;
  @tracked note = '';
  @tracked savedNote = '';
  openNote = (event: Event) => {
    this.presentingElement = pageOf(event);
    this.note = this.savedNote;
    this.noteOpen = true;
  };
  setNote = (value: unknown) => (this.note = String(value ?? ''));
  saveNote = (event: Event) => void modalOf(event)?.dismiss(this.note, 'save');
  cancelNote = (event: Event) => void modalOf(event)?.dismiss(undefined, 'cancel');

  /** Saving, or closing without changes, closes at once; anything else asks first (also a swipe down). */
  canDismissNote = async (_data?: unknown, role?: string): Promise<boolean> => {
    if (role === 'save' || this.note === this.savedNote) return true;
    const sheet = await actionSheetController.create({
      header: 'Discard your changes?',
      buttons: [
        { text: 'Discard changes', role: 'destructive' },
        { text: 'Keep editing', role: 'cancel' },
      ],
    });
    await sheet.present();
    // onDidDismiss, not onWillDismiss: core only unlocks the body once no overlay is left on screen.
    const { role: answer } = await sheet.onDidDismiss();
    this.log.add('canDismiss', answer, { closeRole: role });
    return answer === 'destructive';
  };

  noteDismissed = (event: DismissEvent) => {
    if (event.detail.role === 'save') this.savedNote = event.detail.data as string;
    // No unsaved changes left: setting `@isOpen` to false makes core call `dismiss()`, and so `canDismiss`, again.
    this.note = this.savedNote;
    this.noteOpen = false;
    this.log.dismissed('IonModal canDismiss', event);
  };

  // useIonModal: a Glimmer component, its args, the page's owner
  trip: Trip = { from: 'CDMX', to: 'Oaxaca', seats: ['3A', '3B', '7C', '12D'] };
  @tracked seat: string | undefined;

  tripModal: UseIonModalResult = useIonModal(this, TripDetails, () => ({
    trip: this.trip,
    onClose: (data?: unknown, role?: string) => this.tripModal.dismiss(data, role),
  }));

  openTrip = () =>
    this.tripModal.present({
      onDidDismiss: (event) => {
        if (event.detail.role === 'confirm') this.seat = (event.detail.data as { seat: string }).seat;
        this.log.dismissed('useIonModal', event);
      },
    });

  // modalController: create, present, then wait for the result
  @tracked color = 'primary';

  openColors = async () => {
    const modal = await modalController.create({
      component: ColorPicker,
      componentProps: { colors: COLORS, current: this.color },
      // Without it the contents render with a page-wide owner that has none of the app's services.
      delegate: EmberDelegate(getOwner(this)),
      breakpoints: [0, 0.6, 1],
      initialBreakpoint: 0.6,
    });
    await modal.present();
    const { data, role } = await modal.onDidDismiss();
    if (role === 'select') this.color = data as string;
    this.log.add('modalController', role, data);
  };

  <template>
    <IonList @inset={{true}} id="modals">
      <IonListHeader><IonLabel>IonModal</IonLabel></IonListHeader>
      <IonItem @button={{true}} @detail={{true}} id="modal-form" {{on "click" this.openForm}}>
        <IonLabel>
          <h2>Inline, with a form</h2>
          <p>@isOpen · Save returns the values: dismiss(data, "confirm")</p>
        </IonLabel>
        {{#if this.contact}}<IonNote slot="end" id="modal-form-result">{{this.contact.name}}</IonNote>{{/if}}
      </IonItem>
      <IonItem @button={{true}} @detail={{true}} id="modal-sheet">
        <IonLabel><h2>Sheet</h2><p>@trigger · breakpoints · initialBreakpoint 0.5 · handle</p></IonLabel>
        <IonNote slot="end" id="modal-sheet-result">{{this.place}}</IonNote>
      </IonItem>
      <IonItem @button={{true}} @detail={{true}} id="modal-card" {{on "click" this.openCard}}>
        <IonLabel><h2>Card</h2><p>@presentingElement: the page scales back (iOS)</p></IonLabel>
      </IonItem>
      <IonItem>
        <IonLabel><h2>Kept mounted</h2><p>@keepContentsMounted</p></IonLabel>
        <IonDatetimeButton slot="end" @datetime="modals-datetime" id="modal-datetime-button" />
      </IonItem>
      <IonItem @button={{true}} @detail={{true}} id="modal-can-dismiss" {{on "click" this.openNote}}>
        <IonLabel>
          <h2>Confirm before closing</h2>
          <p>@canDismiss asks with an action sheet when there are changes</p>
        </IonLabel>
      </IonItem>
      <IonItem @button={{true}} @detail={{true}} id="modal-hook" {{on "click" this.openTrip}}>
        <IonLabel>
          <h2>useIonModal(this, TripDetails, args)</h2>
          <p>contents inject service:overlay-log and service:ion-router</p>
        </IonLabel>
        {{#if this.seat}}<IonNote slot="end" id="modal-hook-result">{{this.seat}}</IonNote>{{/if}}
      </IonItem>
      <IonItem @button={{true}} @detail={{true}} id="modal-controller" {{on "click" this.openColors}}>
        <IonLabel><h2>modalController.create</h2><p>component + componentProps, await onDidDismiss()</p></IonLabel>
        <IonNote slot="end" id="modal-controller-result" color={{this.color}}>{{this.color}}</IonNote>
      </IonItem>
    </IonList>

    <IonModal @isOpen={{this.formOpen}} @onDidDismiss={{this.formDismissed}} id="form-modal">
      <IonHeader>
        <IonToolbar>
          <IonButtons slot="start">
            <IonButton id="form-cancel" {{on "click" (fn this.closeForm "cancel")}}>Cancel</IonButton>
          </IonButtons>
          <IonTitle>Contact</IonTitle>
          <IonButtons slot="end">
            <IonButton id="form-save" @strong={{true}} {{on "click" (fn this.closeForm "confirm")}}>Save</IonButton>
          </IonButtons>
        </IonToolbar>
      </IonHeader>
      <IonContent class="grouped">
        <IonList @inset={{true}}>
          <IonItem>
            <IonInput
              id="form-name"
              @label="Name"
              @placeholder="Ana García"
              @value={{this.name}}
              @onUpdate={{this.setName}}
            />
          </IonItem>
          <IonItem>
            <IonInput
              id="form-email"
              @label="Email"
              @type="email"
              @placeholder="ana@example.com"
              @value={{this.email}}
              @onUpdate={{this.setEmail}}
            />
          </IonItem>
          <IonItem>
            <IonToggle id="form-favorite" @checked={{this.favorite}} @onUpdate={{this.setFavorite}}>Favorite</IonToggle>
          </IonItem>
        </IonList>
      </IonContent>
    </IonModal>

    <IonModal
      @trigger="modal-sheet"
      @breakpoints={{BREAKPOINTS}}
      @initialBreakpoint={{0.5}}
      @handle={{true}}
      @onDidDismiss={{this.sheetDismissed}}
      @onIonBreakpointDidChange={{this.breakpointChanged}}
      id="sheet-modal"
    >
      <IonContent class="ion-padding-top">
        <IonSearchbar @placeholder="Neighborhood" @value={{this.query}} @onUpdate={{this.setQuery}} />
        <IonList>
          {{#each this.places as |place|}}
            <IonItem @button={{true}} @detail={{false}} class="sheet-place" {{on "click" (fn this.choosePlace place)}}>
              <IonLabel>{{place}}</IonLabel>
            </IonItem>
          {{/each}}
        </IonList>
      </IonContent>
    </IonModal>

    <IonModal
      @isOpen={{this.cardOpen}}
      @presentingElement={{this.presentingElement}}
      @onDidDismiss={{this.cardDismissed}}
      id="card-modal"
    >
      <IonHeader>
        <IonToolbar>
          <IonTitle>Card</IonTitle>
          <IonButtons slot="end"><IonButton id="card-close" {{on "click" this.closeCard}}>Close</IonButton></IonButtons>
        </IonToolbar>
      </IonHeader>
      <IonContent class="ion-padding">
        <p>On an iOS phone the page behind scales back and the modal is a card: swipe it down to close it (role
          <code>"gesture"</code>). Material shows a regular modal.</p>
      </IonContent>
    </IonModal>

    <IonModal @keepContentsMounted={{true}} @onDidDismiss={{this.datetimeDismissed}} id="datetime-modal">
      <IonDatetime
        id="modals-datetime"
        @presentation="date"
        @value={{this.when}}
        @onUpdate={{this.setWhen}}
        @showDefaultButtons={{true}}
      />
    </IonModal>

    <IonModal
      @isOpen={{this.noteOpen}}
      @presentingElement={{this.presentingElement}}
      @canDismiss={{this.canDismissNote}}
      @onDidDismiss={{this.noteDismissed}}
      id="note-modal"
    >
      <IonHeader>
        <IonToolbar>
          <IonButtons slot="start"><IonButton
              id="note-cancel"
              {{on "click" this.cancelNote}}
            >Cancel</IonButton></IonButtons>
          <IonTitle>Note</IonTitle>
          <IonButtons slot="end">
            <IonButton id="note-save" @strong={{true}} {{on "click" this.saveNote}}>Save</IonButton>
          </IonButtons>
        </IonToolbar>
      </IonHeader>
      <IonContent class="ion-padding">
        <IonTextarea
          id="note-text"
          @label="Type something, then Cancel or swipe down"
          @labelPlacement="stacked"
          @autoGrow={{true}}
          @value={{this.note}}
          @onUpdate={{this.setNote}}
        />
      </IonContent>
    </IonModal>
  </template>
}
