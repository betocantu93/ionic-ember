import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { fn } from '@ember/helper';
import {
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
  IonNote,
  IonIcon,
  IonToggle,
  IonButton,
  IonAvatar,
  IonThumbnail,
  IonItemGroup,
  IonItemDivider,
  IonItemSliding,
  IonItemOptions,
  IonItemOption,
  IonReorderGroup,
  IonReorder,
} from 'ionic-ember';
import type { ReorderEndEventDetail } from 'ionic-ember';
import {
  wifi,
  bluetooth,
  notifications,
  archive,
  trash,
  mailUnread,
  mailOpen,
} from 'ionicons/icons';

/** A round avatar with initials, as an inline SVG (no network images in the demo). */
export function initials(text: string, hue: number): string {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 80"><rect width="80" height="80" fill="hsl(${hue} 65% 52%)"/><text x="40" y="41" dominant-baseline="central" text-anchor="middle" font-family="system-ui, sans-serif" font-size="30" font-weight="600" fill="white">${text}</text></svg>`;
  return `data:image/svg+xml,${encodeURIComponent(svg)}`;
}

/** A small landscape picture for thumbnails, as an inline SVG. */
export function landscape(hue: number): string {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 80"><rect width="80" height="80" fill="hsl(${hue} 70% 72%)"/><circle cx="58" cy="22" r="10" fill="hsl(${hue + 40} 95% 88%)"/><path d="M0 80 L26 38 L46 62 L58 48 L80 80Z" fill="hsl(${hue} 45% 38%)"/></svg>`;
  return `data:image/svg+xml,${encodeURIComponent(svg)}`;
}

interface Message {
  id: number;
  from: string;
  subject: string;
  preview: string;
  time: string;
  unread: boolean;
  avatar: string;
}

const MESSAGES: Omit<Message, 'avatar'>[] = [
  {
    id: 1,
    from: 'Ada Lovelace',
    subject: 'Notes on the engine',
    preview: 'I attach the translation with my notes, which…',
    time: '9:41',
    unread: true,
  },
  {
    id: 2,
    from: 'Alan Turing',
    subject: 'Lunch on Friday?',
    preview: 'There is a new place near the lab that…',
    time: '8:15',
    unread: true,
  },
  {
    id: 3,
    from: 'Grace Hopper',
    subject: 'Found a bug',
    preview: 'Literally. It was stuck in relay 70, panel F.',
    time: 'Yesterday',
    unread: false,
  },
  {
    id: 4,
    from: 'Katherine Johnson',
    subject: 'Trajectory review',
    preview: 'Numbers check out. Sending the final sheet…',
    time: 'Monday',
    unread: false,
  },
];
const HUES = [210, 150, 330, 30];

function freshMessages(): Message[] {
  return MESSAGES.map((m, i) => ({
    ...m,
    avatar: initials(
      m.from
        .split(' ')
        .map((w) => w[0])
        .join(''),
      HUES[i]!,
    ),
  }));
}

const TASKS = [
  'Write the spec',
  'Review the pull request',
  'Update the changelog',
  'Tag the release',
  'Announce it',
];

const CONTACTS = [
  { letter: 'A', names: ['Ada Lovelace', 'Alan Turing'] },
  { letter: 'G', names: ['Grace Hopper'] },
  { letter: 'K', names: ['Katherine Johnson', 'Ken Thompson'] },
];

const PHOTOS = [
  {
    title: 'Cerro de la Silla',
    meta: '12 photos · Monterrey',
    thumb: landscape(200),
  },
  {
    title: 'Huasteca',
    meta: '48 photos · Santa Catarina',
    thumb: landscape(25),
  },
  { title: 'Chipinque', meta: '7 photos · San Pedro', thumb: landscape(120) },
];

export default class ListsDemo extends Component {
  @tracked taps = 0;
  @tracked notify = true;
  @tracked messages: Message[] = freshMessages();
  @tracked archived = 0;
  @tracked deleted = 0;
  @tracked tasks: string[] = [...TASKS];
  @tracked reordering = true;

  contacts = CONTACTS;
  photos = PHOTOS;

  tap = () => this.taps++;
  setNotify = (checked: boolean) => (this.notify = checked);

  remove = (message: Message) =>
    (this.messages = this.messages.filter((m) => m !== message));

  archive = (message: Message) => {
    this.remove(message);
    this.archived++;
  };

  delete = (message: Message) => {
    this.remove(message);
    this.deleted++;
  };

  /** A sliding item's buttons don't close it: close it, then update the data. */
  toggleUnread = (message: Message, event: Event) => {
    void (event.currentTarget as HTMLElement)
      .closest('ion-item-sliding')
      ?.close();
    this.messages = this.messages.map((m) =>
      m === message ? { ...m, unread: !m.unread } : m,
    );
  };

  resetMessages = () => {
    this.messages = freshMessages();
    this.archived = 0;
    this.deleted = 0;
  };

  /** Pass a copy of the array to `complete`: core returns it reordered and leaves the DOM to Glimmer. */
  reorder = (event: CustomEvent<ReorderEndEventDetail>) => {
    this.tasks = event.detail.complete([...this.tasks]) as string[];
  };

  toggleReorder = () => (this.reordering = !this.reordering);

  get unreadCount(): number {
    return this.messages.filter((m) => m.unread).length;
  }

  get taskOrder(): string {
    return this.tasks.map((t) => TASKS.indexOf(t) + 1).join(', ');
  }

  <template>
    <div class="demo-section"><h2>Inset list, notes, detail</h2></div>
    <div class="demo-grouped">
      <IonList @inset={{true}}>
        <IonItem
          @button={{true}}
          @detail={{true}}
          @onClick={{this.tap}}
          id="wifi-item"
        >
          <IonIcon
            slot="start"
            @icon={{wifi}}
            @color="primary"
            aria-hidden="true"
          />
          <IonLabel>Wi-Fi</IonLabel>
          <IonNote slot="end">Home</IonNote>
        </IonItem>
        <IonItem @button={{true}} @detail={{true}} @onClick={{this.tap}}>
          <IonIcon
            slot="start"
            @icon={{bluetooth}}
            @color="primary"
            aria-hidden="true"
          />
          <IonLabel>Bluetooth</IonLabel>
          <IonNote slot="end">On</IonNote>
        </IonItem>
        <IonItem>
          <IonIcon
            slot="start"
            @icon={{notifications}}
            @color="danger"
            aria-hidden="true"
          />
          <IonToggle
            @checked={{this.notify}}
            @onUpdate={{this.setNotify}}
          >Notifications</IonToggle>
        </IonItem>
        <IonItem
          @routerLink="/components/selection"
          @detail={{true}}
          lines="none"
        >
          <IonLabel>routerLink item</IonLabel>
        </IonItem>
      </IonList>
    </div>
    <div class="demo-section">
      <p class="demo-value" data-value="taps">taps:
        {{this.taps}}
        · notifications:
        {{this.notify}}</p>

      <h2>IonItemSliding</h2>
    </div>
    <IonList id="messages">
      <IonListHeader>
        <IonLabel>Inbox ({{this.unreadCount}} unread)</IonLabel>
        <IonButton @onClick={{this.resetMessages}}>Reset</IonButton>
      </IonListHeader>
      {{#each this.messages key="id" as |message|}}
        <IonItemSliding data-message={{message.id}}>
          <IonItemOptions side="start">
            <IonItemOption
              color="primary"
              @onClick={{fn this.toggleUnread message}}
            >
              <IonIcon
                slot="top"
                @icon={{if message.unread mailOpen mailUnread}}
                aria-hidden="true"
              />
              {{if message.unread "Read" "Unread"}}
            </IonItemOption>
          </IonItemOptions>
          <IonItem @button={{true}} @detail={{false}}>
            <IonAvatar slot="start"><img
                alt=""
                src={{message.avatar}}
              /></IonAvatar>
            <IonLabel>
              <h2 class={{if message.unread "unread"}}>{{message.from}}</h2>
              <h3>{{message.subject}}</h3>
              <p>{{message.preview}}</p>
            </IonLabel>
            <IonNote slot="end" class="message-time">{{message.time}}</IonNote>
          </IonItem>
          <IonItemOptions side="end" @onIonSwipe={{fn this.delete message}}>
            <IonItemOption color="medium" @onClick={{fn this.archive message}}>
              <IonIcon slot="top" @icon={{archive}} aria-hidden="true" />Archive
            </IonItemOption>
            <IonItemOption
              color="danger"
              @expandable={{true}}
              @onClick={{fn this.delete message}}
            >
              <IonIcon slot="top" @icon={{trash}} aria-hidden="true" />Delete
            </IonItemOption>
          </IonItemOptions>
        </IonItemSliding>
      {{else}}
        <IonItem lines="none"><IonLabel color="medium">Inbox zero.</IonLabel></IonItem>
      {{/each}}
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="messages">
        messages:
        {{this.messages.length}}
        · archived:
        {{this.archived}}
        · deleted:
        {{this.deleted}}
      </p>

      <h2>IonReorderGroup</h2>
    </div>
    <IonList id="tasks">
      <IonListHeader>
        <IonLabel>Release checklist</IonLabel>
        <IonButton @onClick={{this.toggleReorder}}>{{if
            this.reordering
            "Done"
            "Edit"
          }}</IonButton>
      </IonListHeader>
      <IonReorderGroup
        @disabled={{if this.reordering false true}}
        @onIonReorderEnd={{this.reorder}}
      >
        {{#each this.tasks as |task|}}
          <IonItem data-task={{task}}>
            <IonLabel>{{task}}</IonLabel>
            <IonReorder slot="end" />
          </IonItem>
        {{/each}}
      </IonReorderGroup>
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="tasks">order: [{{this.taskOrder}}]</p>

      <h2>IonItemGroup and IonItemDivider</h2>
    </div>
    <IonList>
      {{#each this.contacts as |group|}}
        <IonItemGroup>
          <IonItemDivider @sticky={{true}}><IonLabel
            >{{group.letter}}</IonLabel></IonItemDivider>
          {{#each group.names as |name|}}
            <IonItem><IonLabel>{{name}}</IonLabel></IonItem>
          {{/each}}
        </IonItemGroup>
      {{/each}}
    </IonList>

    <div class="demo-section"><h2>IonThumbnail, lines="full"</h2></div>
    <IonList lines="full">
      {{#each this.photos as |album|}}
        <IonItem @button={{true}}>
          <IonThumbnail slot="start"><img
              alt=""
              src={{album.thumb}}
            /></IonThumbnail>
          <IonLabel>
            <h2>{{album.title}}</h2>
            <p>{{album.meta}}</p>
          </IonLabel>
        </IonItem>
      {{/each}}
    </IonList>
  </template>
}
