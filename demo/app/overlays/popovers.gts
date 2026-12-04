import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import type { OverlayEventDetail } from '@ionic/core/components';
import {
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
  IonNote,
  IonPopover,
  IonContent,
  IonButton,
  useIonPopover,
} from 'ionic-ember';
import { copyOutline, createOutline, shareOutline, trashOutline } from 'ionicons/icons';
import PopoverMenu from './popover-menu.gts';
import type { MenuItem } from './popover-menu.gts';
import type OverlayLogService from '../services/overlay-log.ts';

type DismissEvent = CustomEvent<OverlayEventDetail>;

const SORTS = ['Newest', 'Oldest', 'Name'];
const MENU: MenuItem[] = [
  { value: 'edit', label: 'Edit', icon: createOutline },
  { value: 'duplicate', label: 'Duplicate', icon: copyOutline },
  { value: 'share', label: 'Share', icon: shareOutline },
  { value: 'delete', label: 'Delete', icon: trashOutline },
];

/** IonPopover: `@trigger`, inline `@isOpen` at the pointer (`@event`), and `useIonPopover` with a component. */
export default class PopoversSection extends Component {
  @service('overlay-log') declare log: OverlayLogService;

  // @trigger + @dismissOnSelect
  @tracked sort = 'Newest';
  setSort = (sort: string) => (this.sort = sort);
  sortDismissed = (event: DismissEvent) => this.log.dismissed('IonPopover @trigger', event);

  // Inline, at the event's position
  @tracked pointOpen = false;
  @tracked pointEvent: MouseEvent | undefined;
  @tracked point = '';

  openAtPoint = (event: MouseEvent) => {
    const box = (event.currentTarget as HTMLElement).getBoundingClientRect();
    this.point = `${Math.round(event.clientX - box.left)}, ${Math.round(event.clientY - box.top)}`;
    this.pointEvent = event;
    this.pointOpen = true;
  };

  closePoint = (role: string, event: Event) =>
    void (event.target as HTMLElement).closest('ion-popover')?.dismiss(this.point, role);

  pointDismissed = (event: DismissEvent) => {
    this.pointOpen = false;
    this.pointEvent = undefined;
    this.log.dismissed('IonPopover @event', event);
  };

  // useIonPopover with a component
  menu = useIonPopover(this, PopoverMenu, {
    items: MENU,
    onSelect: (value: string) => void this.menu.dismiss(value, 'select'),
  });

  openMenu = (event: MouseEvent) =>
    this.menu.present({
      event,
      side: 'bottom',
      alignment: 'end',
      onDidDismiss: (e) => this.log.dismissed('useIonPopover', e),
    });

  <template>
    <IonList @inset={{true}} id="popovers">
      <IonListHeader><IonLabel>IonPopover</IonLabel></IonListHeader>
      <IonItem @button={{true}} @detail={{false}} id="popover-trigger">
        <IonLabel><h2>Sort by</h2><p>@trigger · @dismissOnSelect</p></IonLabel>
        <IonNote slot="end" id="popover-sort">{{this.sort}}</IonNote>
      </IonItem>
      <IonItem>
        <IonLabel><h2>useIonPopover(this, PopoverMenu, args)</h2><p>present({ event }) next to the button</p></IonLabel>
        <IonButton slot="end" fill="clear" id="popover-hook" {{on "click" this.openMenu}}>More</IonButton>
      </IonItem>
      <IonItem>
        <IonLabel class="ion-text-wrap">
          <h2>Inline at the pointer</h2>
          <p>@isOpen · @event · @reference="event": tap anywhere in the box</p>
          <div class="popover-box" id="popover-box" role="button" {{on "click" this.openAtPoint}}>Tap here</div>
        </IonLabel>
      </IonItem>
    </IonList>

    <IonPopover
      @trigger="popover-trigger"
      @dismissOnSelect={{true}}
      @onDidDismiss={{this.sortDismissed}}
      id="sort-popover"
    >
      <IonContent>
        <IonList @lines="none">
          {{#each SORTS as |sort|}}
            <IonItem @button={{true}} @detail={{false}} class="sort-option" {{on "click" (fn this.setSort sort)}}>
              <IonLabel>{{sort}}</IonLabel>
            </IonItem>
          {{/each}}
        </IonList>
      </IonContent>
    </IonPopover>

    <IonPopover
      @isOpen={{this.pointOpen}}
      @event={{this.pointEvent}}
      @reference="event"
      @onDidDismiss={{this.pointDismissed}}
      id="point-popover"
    >
      <IonContent class="ion-padding">
        <p>Opened at <strong>{{this.point}}</strong></p>
        <IonButton size="small" id="point-pin" {{on "click" (fn this.closePoint "pin")}}>Pin here</IonButton>
      </IonContent>
    </IonPopover>
  </template>
}
