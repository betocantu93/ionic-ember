import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { fn } from '@ember/helper';
import { on } from '@ember/modifier';
import {
  IonCard,
  IonCardHeader,
  IonCardTitle,
  IonCardSubtitle,
  IonCardContent,
  IonChip,
  IonBadge,
  IonAvatar,
  IonThumbnail,
  IonIcon,
  IonLabel,
  IonList,
  IonItem,
  IonButton,
} from 'ionic-ember';
import {
  closeCircle,
  pin,
  heart,
  heartOutline,
  mail,
  home,
  chatbubbles,
  notifications,
  checkmark,
} from 'ionicons/icons';
import { initials, landscape } from './lists.gts';

const FILTERS = ['Open now', 'Outdoor seating', 'Vegetarian', 'Pet friendly'];

export default class CardsDemo extends Component {
  cover = landscape(200);
  ada = initials('AL', 210);
  grace = initials('GH', 330);
  people = [
    initials('AL', 210),
    initials('AT', 150),
    initials('GH', 330),
    initials('KJ', 30),
  ];
  thumbs = [landscape(200), landscape(25), landscape(120), landscape(280)];
  filterNames = FILTERS;

  @tracked taps = 0;
  @tracked liked = false;
  @tracked selected: string[] = ['Open now'];
  @tracked tags: string[] = ['ember', 'ionic', 'glimmer', 'vite'];
  @tracked inbox = 4;
  @tracked chats = 12;
  @tracked alerts = 1;

  get selectedText(): string {
    return this.selected.join(', ');
  }

  get tagsText(): string {
    return this.tags.join(', ');
  }

  tap = () => this.taps++;
  toggleLike = () => (this.liked = !this.liked);

  isSelected = (name: string) => this.selected.includes(name);
  toggleFilter = (name: string) => {
    this.selected = this.isSelected(name)
      ? this.selected.filter((s) => s !== name)
      : [...this.selected, name];
  };
  removeTag = (tag: string) => (this.tags = this.tags.filter((t) => t !== tag));
  resetTags = () => (this.tags = ['ember', 'ionic', 'glimmer', 'vite']);

  readInbox = () => (this.inbox = 0);
  readChats = () => (this.chats = 0);
  readAlerts = () => (this.alerts = 0);

  <template>
    <div class="demo-section"><h2>IonCard</h2></div>
    <div class="demo-cards">
      <IonCard>
        <img alt="" src={{this.cover}} class="card-cover" />
        <IonCardHeader>
          <IonCardTitle>Cerro de la Silla</IonCardTitle>
          <IonCardSubtitle>Nuevo León</IonCardSubtitle>
        </IonCardHeader>
        <IonCardContent>
          A 1,820 m saddle-shaped mountain east of Monterrey. The trail climbs
          1,200 m in about 4 km.
        </IonCardContent>
        <div class="card-actions">
          <IonButton fill="clear" @onClick={{this.toggleLike}} id="like-button">
            <IonIcon
              slot="start"
              @icon={{if this.liked heart heartOutline}}
              @color={{if this.liked "danger"}}
            />{{if this.liked "Liked" "Like"}}
          </IonButton>
          <IonButton fill="clear">Share</IonButton>
        </div>
      </IonCard>

      <IonCard @button={{true}} @onClick={{this.tap}} id="button-card">
        <IonCardHeader>
          <IonCardTitle>Button card</IonCardTitle>
          <IonCardSubtitle>@button=true, ripple and focus styles</IonCardSubtitle>
        </IonCardHeader>
        <IonCardContent>Tapped {{this.taps}} times.</IonCardContent>
      </IonCard>

      <IonCard @routerLink="/components/lists" id="link-card">
        <IonCardHeader>
          <IonCardTitle>routerLink card</IonCardTitle>
          <IonCardSubtitle>Pushes the Lists demo</IonCardSubtitle>
        </IonCardHeader>
      </IonCard>

      <IonCard>
        <IonCardHeader><IonCardTitle>Card with a list</IonCardTitle></IonCardHeader>
        <IonList lines="none">
          <IonItem>
            <IonAvatar slot="start"><img alt="" src={{this.ada}} /></IonAvatar>
            <IonLabel>Ada Lovelace<p>Analyst</p></IonLabel>
            <IonBadge slot="end" color="success">Online</IonBadge>
          </IonItem>
          <IonItem>
            <IonAvatar slot="start"><img
                alt=""
                src={{this.grace}}
              /></IonAvatar>
            <IonLabel>Grace Hopper<p>Rear admiral</p></IonLabel>
            <IonBadge slot="end" color="medium">Away</IonBadge>
          </IonItem>
        </IonList>
      </IonCard>
    </div>

    <div class="demo-section">
      <h2>IonChip</h2>
      <div class="demo-row">
        <IonChip>Default</IonChip>
        <IonChip @outline={{true}}>Outline</IonChip>
        <IonChip color="primary"><IonIcon @icon={{pin}} />With icon</IonChip>
        <IonChip>
          <IonAvatar><img alt="" src={{this.ada}} /></IonAvatar>
          <IonLabel>Avatar</IonLabel>
        </IonChip>
        <IonChip @disabled={{true}}>Disabled</IonChip>
      </div>

      <h2>Filter chips</h2>
      <div class="demo-row" id="filters">
        {{#each this.filterNames as |name|}}
          <IonChip
            color={{if (this.isSelected name) "primary"}}
            @outline={{if (this.isSelected name) false true}}
            {{on "click" (fn this.toggleFilter name)}}
          >
            {{#if (this.isSelected name)}}<IonIcon @icon={{checkmark}} />{{/if}}
            <IonLabel>{{name}}</IonLabel>
          </IonChip>
        {{/each}}
      </div>
      <p class="demo-value" data-value="filters">selected: [{{this.selectedText}}]</p>

      <h2>Removable chips</h2>
      <div class="demo-row" id="tags">
        {{#each this.tags as |tag|}}
          <IonChip data-tag={{tag}}>
            <IonLabel>{{tag}}</IonLabel>
            <IonIcon
              @icon={{closeCircle}}
              role="button"
              aria-label="Remove {{tag}}"
              {{on "click" (fn this.removeTag tag)}}
            />
          </IonChip>
        {{else}}
          <IonButton
            size="small"
            fill="outline"
            @onClick={{this.resetTags}}
          >Restore tags</IonButton>
        {{/each}}
      </div>
      <p class="demo-value" data-value="tags">tags: [{{this.tagsText}}]</p>

      <h2>IonBadge</h2>
      <div class="demo-row">
        <IonBadge>1</IonBadge>
        <IonBadge color="secondary">22</IonBadge>
        <IonBadge color="success">New</IonBadge>
        <IonBadge color="warning">Beta</IonBadge>
        <IonBadge color="danger">99+</IonBadge>
        <IonBadge color="medium">Draft</IonBadge>
      </div>

      <h2>In items</h2>
    </div>
    <IonList>
      <IonItem @button={{true}} @onClick={{this.readInbox}} id="inbox-item">
        <IonIcon slot="start" @icon={{mail}} aria-hidden="true" />
        <IonLabel>Inbox</IonLabel>
        {{#if this.inbox}}<IonBadge slot="end">{{this.inbox}}</IonBadge>{{/if}}
      </IonItem>
      <IonItem>
        <IonIcon slot="start" @icon={{notifications}} aria-hidden="true" />
        <IonLabel>Mentions</IonLabel>
        <IonBadge slot="end" color="danger">3</IonBadge>
      </IonItem>
    </IonList>
    <div class="demo-section">
      <h2>On tab-like icons (tap to clear)</h2>
      <div class="demo-tabs">
        <button type="button" class="demo-tab" id="tab-home">
          <IonIcon @icon={{home}} aria-hidden="true" /><span>Home</span>
        </button>
        <button
          type="button"
          class="demo-tab"
          id="tab-chats"
          {{on "click" this.readChats}}
        >
          <IonIcon @icon={{chatbubbles}} aria-hidden="true" /><span>Chats</span>
          {{#if this.chats}}<IonBadge
              color="danger"
            >{{this.chats}}</IonBadge>{{/if}}
        </button>
        <button
          type="button"
          class="demo-tab"
          id="tab-alerts"
          {{on "click" this.readAlerts}}
        >
          <IonIcon @icon={{notifications}} aria-hidden="true" /><span
          >Alerts</span>
          {{#if this.alerts}}<IonBadge
              color="danger"
              class="dot"
              aria-label="Unread alerts"
            />{{/if}}
        </button>
      </div>
      <p class="demo-value" data-value="badges">inbox:
        {{this.inbox}}
        · chats:
        {{this.chats}}
        · alerts:
        {{this.alerts}}</p>

      <h2>IonAvatar</h2>
      <div class="demo-row">
        {{#each this.people as |src|}}
          <IonAvatar><img alt="" src={{src}} /></IonAvatar>
        {{/each}}
      </div>

      <h2>IonThumbnail</h2>
      <div class="demo-row">
        {{#each this.thumbs as |src|}}
          <IonThumbnail><img alt="" src={{src}} /></IonThumbnail>
        {{/each}}
        <IonThumbnail class="thumb-large"><img
            alt=""
            src={{this.cover}}
          /></IonThumbnail>
      </div>
    </div>
  </template>
}
