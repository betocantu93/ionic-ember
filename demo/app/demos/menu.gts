import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { fn } from '@ember/helper';
import {
  IonMenu,
  IonMenuButton,
  IonMenuToggle,
  IonSplitPane,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonButton,
  IonContent,
  IonList,
  IonItem,
  IonIcon,
  IonLabel,
  IonSegment,
  IonSegmentButton,
  IonToggle,
  IonText,
  menuController,
  generateId,
} from 'ionic-ember';
import type { MenuCustomEvent } from 'ionic-ember';
import {
  archiveOutline,
  mailOutline,
  paperPlaneOutline,
  trashOutline,
  optionsOutline,
} from 'ionicons/icons';
import inView from './menu/in-view.ts';

type MenuType = 'overlay' | 'reveal' | 'push';

const FOLDERS = [
  { name: 'Inbox', icon: mailOutline },
  { name: 'Sent', icon: paperPlaneOutline },
  { name: 'Archive', icon: archiveOutline },
  { name: 'Trash', icon: trashOutline },
];

/**
 * Self-contained: each menu sits next to the element it covers (`@contentId`) inside a positioned frame, so the
 * demo needs nothing at the app level. Ids are per instance, since the router can keep two copies of a page mounted.
 */
export default class MenuDemo extends Component {
  readonly uid = generateId('demo-menu');
  readonly startId = `demo-menu-start-${this.uid}`;
  readonly endId = `demo-menu-end-${this.uid}`;
  readonly contentId = `demo-menu-content-${this.uid}`;
  readonly paneMenuId = `demo-pane-menu-${this.uid}`;
  readonly paneContentId = `demo-pane-content-${this.uid}`;

  @tracked menuType: MenuType = 'overlay';
  @tracked folder = 'Inbox';
  @tracked status = 'closed';
  /** A menu's swipe listens on the whole document: it is turned off while the frame is scrolled away. */
  @tracked frameVisible = true;
  @tracked alwaysShowPane = false;
  @tracked paneVisible = false;

  setType = (value: string | number | undefined) =>
    (this.menuType = value as MenuType);
  setFrameVisible = (visible: boolean) => (this.frameVisible = visible);
  setAlwaysShowPane = (value: boolean) => (this.alwaysShowPane = value);

  /** `true` forces the side pane; a breakpoint name shows it from that width up. */
  get when(): boolean | string {
    return this.alwaysShowPane ? true : 'md';
  }

  openStart = () => menuController.open(this.startId);
  toggleEnd = () => menuController.toggle(this.endId);
  closeAny = () => menuController.close();

  pick = (name: string) => (this.folder = name);

  didOpen = (event: MenuCustomEvent) =>
    (this.status = `${event.target.side} menu open`);
  didClose = () => (this.status = 'closed');

  paneChanged = (event: CustomEvent<{ visible: boolean }>) =>
    (this.paneVisible = event.detail.visible);

  <template>
    <div class="demo-section">
      <h2>IonMenu, IonMenuButton, IonMenuToggle</h2>
      <IonText color="medium"><p class="demo-note">Use the menu buttons, the
          buttons that call menuController, or swipe from an edge of the screen.
          On iOS, once this page can go back, the left edge swipes back instead:
          a start menu swipes in Material mode, or here when the demo is opened
          directly.</p></IonText>
    </div>

    <div
      class="demo-menu-frame"
      id="menu-frame"
      {{inView this.setFrameVisible}}
    >
      <IonMenu
        side="start"
        type={{this.menuType}}
        @menuId={{this.startId}}
        @contentId={{this.contentId}}
        @swipeGesture={{this.frameVisible}}
        @onIonDidOpen={{this.didOpen}}
        @onIonDidClose={{this.didClose}}
      >
        <IonHeader>
          <IonToolbar color="primary"><IonTitle>Folders</IonTitle></IonToolbar>
        </IonHeader>
        <IonContent>
          <IonList>
            {{#each FOLDERS as |folder|}}
              <IonMenuToggle @menu={{this.startId}} @autoHide={{false}}>
                <IonItem
                  @button={{true}}
                  @detail={{false}}
                  @onClick={{fn this.pick folder.name}}
                >
                  <IonIcon
                    slot="start"
                    @icon={{folder.icon}}
                    aria-hidden="true"
                  />
                  <IonLabel>{{folder.name}}</IonLabel>
                </IonItem>
              </IonMenuToggle>
            {{/each}}
          </IonList>
        </IonContent>
      </IonMenu>

      <IonMenu
        side="end"
        type={{this.menuType}}
        @menuId={{this.endId}}
        @contentId={{this.contentId}}
        @swipeGesture={{this.frameVisible}}
        @onIonDidOpen={{this.didOpen}}
        @onIonDidClose={{this.didClose}}
      >
        <IonHeader>
          <IonToolbar color="tertiary"><IonTitle>Filters</IonTitle></IonToolbar>
        </IonHeader>
        <IonContent class="ion-padding">
          <p>An end-side menu. Tap the backdrop to close it.</p>
          <IonMenuToggle @menu={{this.endId}}>
            <IonButton expand="block" fill="outline">Done</IonButton>
          </IonMenuToggle>
        </IonContent>
      </IonMenu>

      <div class="ion-page" id={{this.contentId}}>
        <IonHeader>
          <IonToolbar>
            <IonButtons slot="start">
              <IonMenuButton @menu={{this.startId}} id="menu-button-start" />
            </IonButtons>
            <IonTitle>{{this.folder}}</IonTitle>
            <IonButtons slot="end">
              <IonMenuButton @menu={{this.endId}} id="menu-button-end">
                <IonIcon @icon={{optionsOutline}} aria-hidden="true" />
              </IonMenuButton>
            </IonButtons>
          </IonToolbar>
        </IonHeader>
        <IonContent class="ion-padding">
          <IonSegment @value={{this.menuType}} @onUpdate={{this.setType}}>
            <IonSegmentButton value="overlay"><IonLabel
              >overlay</IonLabel></IonSegmentButton>
            <IonSegmentButton value="reveal"><IonLabel
              >reveal</IonLabel></IonSegmentButton>
            <IonSegmentButton value="push"><IonLabel
              >push</IonLabel></IonSegmentButton>
          </IonSegment>
          <div class="demo-row demo-menu-actions">
            <IonButton
              size="small"
              id="menu-open-start"
              @onClick={{this.openStart}}
            >open(start)</IonButton>
            <IonButton
              size="small"
              id="menu-toggle-end"
              @onClick={{this.toggleEnd}}
            >toggle(end)</IonButton>
            <IonButton
              size="small"
              fill="outline"
              @onClick={{this.closeAny}}
            >close()</IonButton>
          </div>
          <p class="demo-value" id="menu-status">{{this.status}}</p>
        </IonContent>
      </div>
    </div>

    <div class="demo-section">
      <h2>IonSplitPane</h2>
      <IonText color="medium"><p class="demo-note">The menu is a side pane from
          768px up (<code>when="md"</code>), a regular menu below.</p></IonText>
    </div>
    <IonItem lines="none">
      <IonToggle
        id="pane-always"
        @checked={{this.alwaysShowPane}}
        @onUpdate={{this.setAlwaysShowPane}}
      >Always show the side pane</IonToggle>
    </IonItem>

    <div class="demo-menu-frame demo-menu-frame--short">
      <IonSplitPane
        @contentId={{this.paneContentId}}
        @when={{this.when}}
        @onIonSplitPaneVisible={{this.paneChanged}}
      >
        <IonMenu
          @menuId={{this.paneMenuId}}
          @contentId={{this.paneContentId}}
          @swipeGesture={{false}}
        >
          <IonHeader>
            <IonToolbar><IonTitle>Folders</IonTitle></IonToolbar>
          </IonHeader>
          <IonContent>
            <IonList>
              {{#each FOLDERS as |folder|}}
                <IonMenuToggle @menu={{this.paneMenuId}} @autoHide={{false}}>
                  <IonItem
                    @button={{true}}
                    @detail={{false}}
                    @onClick={{fn this.pick folder.name}}
                  >
                    <IonIcon
                      slot="start"
                      @icon={{folder.icon}}
                      aria-hidden="true"
                    />
                    <IonLabel>{{folder.name}}</IonLabel>
                  </IonItem>
                </IonMenuToggle>
              {{/each}}
            </IonList>
          </IonContent>
        </IonMenu>

        <div class="ion-page" id={{this.paneContentId}}>
          <IonHeader>
            <IonToolbar>
              <IonButtons slot="start">
                <IonMenuButton
                  @menu={{this.paneMenuId}}
                  id="pane-menu-button"
                />
              </IonButtons>
              <IonTitle>{{this.folder}}</IonTitle>
            </IonToolbar>
          </IonHeader>
          <IonContent class="ion-padding">
            <p class="demo-value" id="pane-status">side pane
              {{if this.paneVisible "visible" "hidden"}}</p>
            <p>The menu button hides itself while the pane is visible.</p>
          </IonContent>
        </div>
      </IonSplitPane>
    </div>
  </template>
}
