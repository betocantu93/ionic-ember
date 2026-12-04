# Scrolling

<DemoFrame path="/components/scrolling" class="float" />

`IonContent` is a page's scroll container. `IonRefresher` (pull to refresh) and `IonInfiniteScroll` (load more at the
end) attach to the `IonContent` they are in, and `IonContent` itself reports scroll events and scrolls from code.

## IonRefresher, IonRefresherContent

Put the refresher first, as a direct child of the page's `IonContent`, with `slot="fixed"`. `ionRefresh` fires when
the user pulls past the threshold and lets go; call `event.detail.complete()` when the data is in, or it keeps
spinning.

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { IonContent, IonRefresher, IonRefresherContent, IonList, IonItem, IonLabel } from 'ionic-ember';
import type { RefresherCustomEvent } from 'ionic-ember';

export default class Feed extends Component {
  @tracked posts: Post[] = [];

  refresh = async (event: RefresherCustomEvent) => {
    try {
      this.posts = await loadPosts();
    } finally {
      event.detail.complete();
    }
  };

  <template>
    <IonContent>
      <IonRefresher slot="fixed" @onIonRefresh={{this.refresh}}>
        <IonRefresherContent @pullingText="Pull to refresh" @refreshingText="Loading…" />
      </IonRefresher>
      <IonList>
        {{#each this.posts as |post|}}
          <IonItem><IonLabel>{{post.title}}</IonLabel></IonItem>
        {{/each}}
      </IonList>
    </IonContent>
  </template>
}
```

- With the default icons, Material mode uses its native-style refresher (a spinner that slides down), and so does iOS
  mode on touch Safari; iOS mode in other browsers gets the classic arrow-and-text one. A `@pullingIcon` that is an
  icon rather than a spinner name always gives the classic one.
- `@pullMin`, `@pullMax` and `@pullFactor` tune the gesture; `@disabled={{true}}` turns it off.
- `ionPullStart` and `ionPullEnd` (with `detail.reason`: `complete` or `cancel`) bracket the gesture; `ionStart` is
  deprecated in favor of `ionPullStart`.
- A component's top-level elements are the direct children of the `IonContent` it is rendered in, so a refresher
  can live in a component that the page renders inside its content, as the demo does.

## IonInfiniteScroll, IonInfiniteScrollContent

Put it after the list. `ionInfinite` fires when the user scrolls within `@threshold` of the end; append the new
items, then call `complete()` on the element. Disable it when there is nothing more to load.

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { IonInfiniteScroll, IonInfiniteScrollContent } from 'ionic-ember';
import type { InfiniteScrollCustomEvent } from 'ionic-ember';

export default class Results extends Component {
  @tracked items: Item[] = [];
  @tracked done = false;

  loadMore = async (event: InfiniteScrollCustomEvent) => {
    const page = await fetchPage(this.items.length);
    this.items = [...this.items, ...page];
    this.done = page.length === 0;
    await event.target.complete();
  };

  <template>
    {{! ...the list }}
    <IonInfiniteScroll @threshold="100px" @disabled={{this.done}} @onIonInfinite={{this.loadMore}}>
      <IonInfiniteScrollContent @loadingSpinner="bubbles" @loadingText="Loading more…" />
    </IonInfiniteScroll>
  </template>
}
```

`@threshold` is a distance (`"100px"`) or a share of the content's height (`"15%"`, the default).
`@position="top"` loads when scrolling up instead, for chat-like lists.

## IonContent scroll events

Scroll events are off by default: set `@scrollEvents={{true}}`, then use `@onIonScrollStart`, `@onIonScroll` and
`@onIonScrollEnd`. `ionScroll`'s `detail` has `scrollTop`, `scrollLeft`, `deltaY`, `velocityY` and more.

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { IonContent, IonButton } from 'ionic-ember';
import type { ScrollCustomEvent } from 'ionic-ember';

export default class Article extends Component {
  @tracked scrollTop = 0;

  onScroll = (event: ScrollCustomEvent) => (this.scrollTop = event.detail.scrollTop);

  toTop = (event: Event) => {
    void (event.target as HTMLElement).closest('ion-content')?.scrollToTop(500);
  };

  <template>
    <IonContent @scrollEvents={{true}} @onIonScroll={{this.onScroll}}>
      {{! ... }}
      <IonButton @onClick={{this.toTop}}>Back to top</IonButton>
    </IonContent>
  </template>
}
```

The element's methods: `scrollToTop(duration)`, `scrollToBottom(duration)`, `scrollToPoint(x, y, duration)`,
`scrollByPoint(x, y, duration)`, and `getScrollElement()`, which resolves to the inner element that actually scrolls
(read its `scrollTop` or `scrollHeight`, or call `scrollTo` on it). Reach the element with `closest('ion-content')`,
`document.getElementById`, or a modifier on `IonContent`.

Events fire many times per second: keep the handler cheap. To react to "scrolled past a point", compare against the
previous value before setting tracked state.
