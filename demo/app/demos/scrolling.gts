import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import {
  IonRefresher,
  IonRefresherContent,
  IonInfiniteScroll,
  IonInfiniteScrollContent,
  IonContent,
  IonList,
  IonItem,
  IonLabel,
  IonButton,
  IonText,
  generateId,
} from 'ionic-ember';
import type {
  RefresherCustomEvent,
  InfiniteScrollCustomEvent,
  ScrollCustomEvent,
} from 'ionic-ember';

const LIMIT = 60;
const PAGE = 15;

function range(from: number, count: number): number[] {
  return Array.from({ length: count }, (_, i) => from + i);
}

const LINES = range(1, 30);

/**
 * The page's `IonContent` (`templates/tabs/component.gts`) is the scroll container: this component's top-level
 * elements are its direct children, so `IonRefresher` and `IonInfiniteScroll` attach to it. The scroll-events box is
 * a nested `IonContent` of its own.
 */
export default class ScrollingDemo extends Component {
  /** Rows the infinite scroll appends. */
  @tracked rows = range(1, PAGE);
  /** Rows the refresher prepends, newest first. */
  @tracked fresh: number[] = [];
  /** Per instance: the router can keep two copies of a page mounted. */
  readonly boxId = `demo-scroll-box-${generateId('demo-scroll')}`;
  @tracked scrollTop = 0;
  @tracked scrolling = false;

  private timers = new Set<ReturnType<typeof setTimeout>>();

  constructor(owner: Owner, args: object) {
    super(owner, args);
    registerDestructor(this, () => this.timers.forEach(clearTimeout));
  }

  /** A fake request: runs `done` after `ms`, unless the page was destroyed first. */
  private later(ms: number, done: () => void): void {
    const timer = setTimeout(() => {
      this.timers.delete(timer);
      done();
    }, ms);
    this.timers.add(timer);
  }

  get done(): boolean {
    return this.rows.length >= LIMIT;
  }

  refresh = (event: RefresherCustomEvent) => {
    this.later(1000, () => {
      this.fresh = [this.fresh.length + 1, ...this.fresh];
      event.detail.complete();
    });
  };

  loadMore = (event: InfiniteScrollCustomEvent) => {
    this.later(800, () => {
      const count = Math.min(PAGE, LIMIT - this.rows.length);
      this.rows = [...this.rows, ...range(this.rows.length + 1, count)];
      void event.target.complete();
    });
  };

  onScrollStart = () => (this.scrolling = true);
  onScroll = (event: ScrollCustomEvent) =>
    (this.scrollTop = Math.round(event.detail.scrollTop));
  onScrollEnd = () => (this.scrolling = false);

  scrollBoxToTop = () => {
    const box = document.getElementById(
      this.boxId,
    ) as HTMLIonContentElement | null;
    void box?.scrollToTop(500);
  };

  scrollPageToTop = async (event: Event) => {
    const content = (event.target as HTMLElement).closest('ion-content');
    const scrollEl = await content?.getScrollElement();
    scrollEl?.scrollTo({ top: 0, behavior: 'smooth' });
  };

  <template>
    <IonRefresher slot="fixed" @onIonRefresh={{this.refresh}}>
      <IonRefresherContent
        @pullingText="Pull to add a row"
        @refreshingText="Loading…"
      />
    </IonRefresher>

    <div class="demo-section">
      <h2>IonContent scroll events</h2>
      <IonText color="medium"><p class="demo-note">A nested IonContent with
          <code>@scrollEvents=true</code>. Scroll inside the box.</p></IonText>
    </div>
    <div class="demo-scroll-box-wrap">
      <IonContent
        id={{this.boxId}}
        @scrollEvents={{true}}
        @onIonScrollStart={{this.onScrollStart}}
        @onIonScroll={{this.onScroll}}
        @onIonScrollEnd={{this.onScrollEnd}}
      >
        <div class="demo-scroll-stripes">
          {{#each LINES as |n|}}
            <p>Line {{n}}</p>
          {{/each}}
        </div>
      </IonContent>
    </div>
    <div class="demo-section">
      <div class="demo-row">
        <span class="demo-value" id="scroll-top">scrollTop:
          {{this.scrollTop}}{{if this.scrolling " · scrolling"}}</span>
        <IonButton
          size="small"
          fill="outline"
          id="scroll-box-top"
          @onClick={{this.scrollBoxToTop}}
        >scrollToTop()</IonButton>
      </div>

      <h2>IonRefresher and IonInfiniteScroll</h2>
      <IonText color="medium"><p class="demo-note">Pull the page down to add a
          row on top. Scroll to the end to load
          {{PAGE}}
          more, up to
          {{LIMIT}}.</p></IonText>
      <span class="demo-value" id="scroll-count">{{this.rows.length}}
        rows ·
        {{this.fresh.length}}
        new</span>
    </div>

    <IonList id="scroll-list">
      {{#each this.fresh as |n|}}
        <IonItem><IonLabel color="primary">New row {{n}}</IonLabel></IonItem>
      {{/each}}
      {{#each this.rows as |n|}}
        <IonItem><IonLabel>Row {{n}}</IonLabel></IonItem>
      {{/each}}
    </IonList>

    <IonInfiniteScroll
      @threshold="100px"
      @disabled={{this.done}}
      @onIonInfinite={{this.loadMore}}
    >
      <IonInfiniteScrollContent
        @loadingSpinner="bubbles"
        @loadingText="Loading more rows…"
      />
    </IonInfiniteScroll>

    {{#if this.done}}
      <div class="demo-section">
        <p class="demo-value" id="scroll-end">No more rows: the infinite scroll
          is disabled.</p>
        <IonButton
          expand="block"
          fill="outline"
          id="scroll-page-top"
          @onClick={{this.scrollPageToTop}}
        >Back to top (getScrollElement)</IonButton>
      </div>
    {{/if}}
  </template>
}
