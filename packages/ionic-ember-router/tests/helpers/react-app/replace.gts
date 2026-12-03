/**
 * Page groups of `react-router/test/base/src/pages` about params and replace navigations: param-swipe-back,
 * replace-params, replace-sibling.
 */
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { concat } from '@ember/helper';
import { schedule } from '@ember/runloop';
import type { TOC } from '@ember/component/template-only';
import type Owner from '@ember/owner';
import {
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonButton,
  IonBackButton,
  IonItem,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import type IonRouterService from '#src/services/ion-router.ts';
import { ParamsRoute, redirectTo } from '../routes.ts';
import { IonRouterPushButton, NavigateButton } from './nav.gts';
import type { Feature } from './index.gts';

const Header: TOC<{
  Args: { title: string; back?: boolean; defaultHref?: string };
}> = <template>
  <IonHeader>
    <IonToolbar>
      {{#if @back}}
        <IonButtons slot="start"><IonBackButton
            @defaultHref={{@defaultHref}}
          /></IonButtons>
      {{/if}}
      <IonTitle>{{@title}}</IonTitle>
    </IonToolbar>
  </IonHeader>
</template>;

// ---------------------------------------------------------------------------------------------------------------
// param-swipe-back, param-swipe-back-b (issue 27900)
// ---------------------------------------------------------------------------------------------------------------

const PsbStart = <template>
  <IonPage data-pageid="psb-start">
    <Header @title="Param Swipe Back" />
    <IonContent>
      <IonItem @routerLink="/param-swipe-back/user/alex" id="go-to-alex">Go to
        User Alex</IonItem>
      <IonItem @routerLink="/param-swipe-back/user/sean" id="go-to-sean">Go to
        User Sean</IonItem>
      <IonItem @routerLink="/param-swipe-back/middle" id="go-to-middle">Go to
        Middle</IonItem>
    </IonContent>
  </IonPage>
</template>;

const PsbUser: TOC<{ Args: { model: { name: string } } }> = <template>
  <IonPage data-pageid={{concat "psb-user-" @model.name}}>
    <Header @title={{concat "User " @model.name}} @back={{true}} />
    <IonContent>
      <div>User: {{@model.name}}</div>
      <IonItem @routerLink="/param-swipe-back/middle" id="go-to-middle">Go to
        Middle</IonItem>
      <IonItem @routerLink="/param-swipe-back/user/alex" id="go-to-alex">Go to
        User Alex</IonItem>
      <IonItem @routerLink="/param-swipe-back/user/sean" id="go-to-sean">Go to
        User Sean</IonItem>
    </IonContent>
  </IonPage>
</template>;

const PsbMiddle = <template>
  <IonPage data-pageid="psb-middle">
    <Header @title="Middle Page" @back={{true}} />
    <IonContent>
      <div>Middle Page</div>
      <IonItem @routerLink="/param-swipe-back/user/alex" id="go-to-alex">Go to
        User Alex</IonItem>
      <IonItem @routerLink="/param-swipe-back/user/sean" id="go-to-sean">Go to
        User Sean</IonItem>
    </IonContent>
  </IonPage>
</template>;

const PsbItem: TOC<{ Args: { model: { name: string } } }> = <template>
  <IonPage data-pageid={{concat "psb-item-" @model.name}}>
    <Header @title={{concat "Item " @model.name}} @back={{true}} />
    <IonContent>
      <div>Item: {{@model.name}}</div>
      <NavigateButton
        id="replace-with-two"
        @to="/param-swipe-back-b/item/two"
        @replace={{true}}
      >Replace with /item/two</NavigateButton>
      <IonItem
        @routerLink={{concat
          "/param-swipe-back-b/item/"
          @model.name
          "/details"
        }}
        id="go-to-details"
      >Go to Details</IonItem>
    </IonContent>
  </IonPage>
</template>;

const PsbItemDetails: TOC<{ Args: { model: { name: string } } }> = <template>
  <IonPage data-pageid={{concat "psb-item-" @model.name "-details"}}>
    <Header @title={{concat "Details for " @model.name}} @back={{true}} />
    <IonContent>
      <div>Details for item: {{@model.name}}</div>
    </IonContent>
  </IonPage>
</template>;

export const paramSwipeBack: Feature = {
  map() {
    this.route('param-swipe-back', function () {
      this.route('user', { path: 'user/:name' });
      this.route('middle');
    });
    this.route('param-swipe-back-b', function () {
      this.route('item', { path: 'item/:name' });
      this.route('item-details', { path: 'item/:name/details' });
    });
  },
  registrations: {
    'template:param-swipe-back': <template>
      <IonRouterOutlet @ionPage={{true}} id="param-swipe-back" />
    </template>,
    'template:param-swipe-back/index': PsbStart,
    'route:param-swipe-back.user': ParamsRoute,
    'template:param-swipe-back/user': PsbUser,
    'template:param-swipe-back/middle': PsbMiddle,
    'template:param-swipe-back-b': <template>
      <IonRouterOutlet @ionPage={{true}} id="param-swipe-back-b" />
    </template>,
    'route:param-swipe-back-b.item': ParamsRoute,
    'template:param-swipe-back-b/item': PsbItem,
    'route:param-swipe-back-b.item-details': ParamsRoute,
    'template:param-swipe-back-b/item-details': PsbItemDetails,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// replace-params (issues 25640, 31815; flat routes in the root outlet)
// ---------------------------------------------------------------------------------------------------------------

type IdModel = { model: { id: string } };

const RpStep1 = <template>
  <IonPage data-pageid="replace-params-step1">
    <Header @title="Step 1" />
    <IonContent>
      <NavigateButton
        id="go-step2-first"
        @to="/replace-params/step2/first"
        @replace={{true}}
      >Replace to Step 2 (first)</NavigateButton>
      <NavigateButton
        id="go-step2-second"
        @to="/replace-params/step2/second"
        @replace={{true}}
      >Replace to Step 2 (second)</NavigateButton>
    </IonContent>
  </IonPage>
</template>;

const RpStep2: TOC<{ Args: IdModel }> = <template>
  <IonPage data-pageid="replace-params-step2">
    <Header @title="Step 2" />
    <IonContent>
      <p data-testid="step2-param">{{@model.id}}</p>
      <NavigateButton
        id="go-step3"
        @to={{concat "/replace-params/step3/" @model.id}}
        @replace={{true}}
      >Replace to Step 3</NavigateButton>
    </IonContent>
  </IonPage>
</template>;

/** `useState(() => Math.random()...)`: one id per component instance. */
class RpStep3 extends Component<{ Args: IdModel }> {
  mountId = Math.random().toString(36).slice(2, 8);

  <template>
    <IonPage data-pageid="replace-params-step3">
      <Header @title="Step 3" />
      <IonContent>
        <p data-testid="step3-param">{{@model.id}}</p>
        <p data-testid="step3-mount-id">{{this.mountId}}</p>
        <NavigateButton
          id="go-step4"
          @to={{concat "/replace-params/step4/" @model.id}}
        >Push to Step 4</NavigateButton>
      </IonContent>
    </IonPage>
  </template>
}

const RpStep4: TOC<{ Args: IdModel }> = <template>
  <IonPage data-pageid="replace-params-step4">
    <Header
      @title="Step 4"
      @back={{true}}
      @defaultHref="/replace-params/step1"
    />
    <IonContent>
      <p data-testid="step4-param">{{@model.id}}</p>
      {{! Pop back to step1, as the header's flow describes }}
      <IonRouterPushButton
        id="go-to-step1"
        @to="/replace-params/step1"
        @direction="back"
        @action="pop"
      >Go to Step 1</IonRouterPushButton>
      <NavigateButton id="push-to-step1" @to="/replace-params/step1">Push to
        Step 1</NavigateButton>
    </IonContent>
  </IonPage>
</template>;

const RpStep3Route: TOC<{ Args: IdModel }> = <template>
  <RpStep3 @model={{@model}} />
</template>;

export const replaceParams: Feature = {
  map() {
    this.route('replace-params', function () {
      this.route('step1');
      this.route('step2', { path: 'step2/:id' });
      this.route('step3', { path: 'step3/:id' });
      this.route('step4', { path: 'step4/:id' });
    });
  },
  registrations: {
    'route:replace-params.index': redirectTo('replace-params.step1'),
    'template:replace-params/step1': RpStep1,
    'route:replace-params.step2': ParamsRoute,
    'template:replace-params/step2': RpStep2,
    'route:replace-params.step3': ParamsRoute,
    'template:replace-params/step3': RpStep3Route,
    'route:replace-params.step4': ParamsRoute,
    'template:replace-params/step4': RpStep4,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// replace-sibling (issue 31815; flat routes in the root outlet)
// ---------------------------------------------------------------------------------------------------------------

let homeMounts = 0;
let lessonContentMounts = 0;

class Counter {
  @tracked count = 0;
  increment = (): void => {
    this.count++;
  };
}

class ReplaceSiblingHome extends Component {
  mount = ++homeMounts;
  counter = new Counter();

  <template>
    <IonPage data-pageid="replace-sibling-home">
      <Header @title="Home" />
      <IonContent>
        <div data-testid="home-mount">{{this.mount}}</div>
        <div data-testid="home-count">{{this.counter.count}}</div>
        <IonButton
          data-testid="increment"
          {{on "click" this.counter.increment}}
        >Increment</IonButton>
        <IonButton data-testid="open-new" @routerLink="/replace-sibling/new">New
          item</IonButton>
        <IonButton
          data-testid="open-detail"
          @routerLink="/replace-sibling/detail"
        >Open detail</IonButton>
        <IonButton
          data-testid="open-redirect"
          @routerLink="/replace-sibling-redirect"
        >Open list through a redirect</IonButton>
        <IonRouterPushButton
          data-testid="replace-through-gate"
          @to="/replace-sibling-gate"
          @direction="forward"
          @action="replace"
        >Replace through a gate</IonRouterPushButton>
        <IonButton
          data-testid="open-two-hop"
          @routerLink="/replace-sibling/hop1"
        >Open list through two redirects</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

const ReplaceSiblingDetail = <template>
  <IonPage data-pageid="replace-sibling-detail">
    <Header @title="Detail" @back={{true}} />
    <IonContent>
      <IonButton data-testid="open-new" @routerLink="/replace-sibling/new">New
        item</IonButton>
    </IonContent>
  </IonPage>
</template>;

const ReplaceSiblingNew = <template>
  <IonPage data-pageid="replace-sibling-new">
    <Header @title="New item" @back={{true}} />
    <IonContent>
      <IonRouterPushButton
        data-testid="save"
        @to="/replace-sibling/list"
        @direction="forward"
        @action="replace"
      >Save</IonRouterPushButton>
    </IonContent>
  </IonPage>
</template>;

const ReplaceSiblingList = <template>
  <IonPage data-pageid="replace-sibling-list">
    <Header @title="List" @back={{true}} />
    <IonContent><p>The item list.</p></IonContent>
  </IonPage>
</template>;

type LessonModel = { model: { lessonId: string; questionId?: string } };

class ReplaceSiblingLessonContent extends Component<{ Args: LessonModel }> {
  mount = ++lessonContentMounts;
  counter = new Counter();

  <template>
    <IonPage data-pageid="replace-sibling-lesson-content">
      <Header @title={{concat "Lesson " @model.lessonId}} />
      <IonContent>
        <div data-testid="lesson-mount">{{this.mount}}</div>
        <div data-testid="lesson-count">{{this.counter.count}}</div>
        <IonButton
          data-testid="lesson-increment"
          {{on "click" this.counter.increment}}
        >Increment</IonButton>
        <IonButton
          data-testid="start-quiz"
          @routerLink={{concat
            "/replace-sibling/lesson/"
            @model.lessonId
            "/quiz/1"
          }}
        >Start quiz</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

const nextQuestion = (lessonId: string, questionId: string): string =>
  `/replace-sibling/lesson/${lessonId}/quiz/${Number(questionId) + 1}`;

const ReplaceSiblingLessonQuiz: TOC<{
  Args: { model: { lessonId: string; questionId: string } };
}> = <template>
  <IonPage data-pageid="replace-sibling-lesson-quiz">
    <Header @title={{concat "Question " @model.questionId}} @back={{true}} />
    <IonContent>
      <div data-testid="question-id">{{@model.questionId}}</div>
      <IonRouterPushButton
        data-testid="next-question"
        @to={{nextQuestion @model.lessonId @model.questionId}}
        @direction="forward"
        @action="replace"
      >Next question</IonRouterPushButton>
    </IonContent>
  </IonPage>
</template>;

const ReplaceSiblingGateTarget = <template>
  <IonPage data-pageid="replace-sibling-gate-target">
    <Header @title="Gate target" />
    <IonContent><p>Reached through a gate that replaced itself.</p></IonContent>
  </IonPage>
</template>;

/** Renders no IonPage and replaces itself with `@to` once rendered (React's `useEffect`). */
class ReplaceSiblingHop extends Component<{ Args: { to: string } }> {
  @service('ion-router') declare ionRouter: IonRouterService;

  constructor(owner: Owner, args: { to: string }) {
    super(owner, args);
    schedule('afterRender', () => {
      if (this.isDestroying) return;
      this.ionRouter.push(this.args.to, 'forward', 'replace');
    });
  }

  <template></template>
}

const ReplaceSiblingLessonContentRoute: TOC<{ Args: LessonModel }> = <template>
  <ReplaceSiblingLessonContent @model={{@model}} />
</template>;

export const replaceSibling: Feature = {
  map() {
    this.route('replace-sibling', function () {
      this.route('home');
      this.route('detail');
      this.route('new');
      this.route('list');
      this.route('hop1');
      this.route('hop2');
      this.route('lesson-content', { path: 'lesson/:lessonId/content' });
      this.route('lesson-quiz', {
        path: 'lesson/:lessonId/quiz/:questionId',
      });
    });
    this.route('replace-sibling-redirect');
    // Outside /replace-sibling so Home isn't a sibling of the target and only the page-less view cleanup can
    // unmount it.
    this.route('replace-sibling-gate', function () {
      this.route('target');
    });
  },
  registrations: {
    'template:replace-sibling/home': <template>
      <ReplaceSiblingHome />
    </template>,
    'template:replace-sibling/detail': ReplaceSiblingDetail,
    'template:replace-sibling/new': ReplaceSiblingNew,
    'template:replace-sibling/list': ReplaceSiblingList,
    'template:replace-sibling/hop1': <template>
      <ReplaceSiblingHop @to="/replace-sibling/hop2" />
    </template>,
    'template:replace-sibling/hop2': <template>
      <ReplaceSiblingHop @to="/replace-sibling/list" />
    </template>,
    'route:replace-sibling.lesson-content': ParamsRoute,
    'template:replace-sibling/lesson-content': ReplaceSiblingLessonContentRoute,
    'route:replace-sibling.lesson-quiz': ParamsRoute,
    'template:replace-sibling/lesson-quiz': ReplaceSiblingLessonQuiz,
    'route:replace-sibling-redirect': redirectTo('replace-sibling.list'),
    'template:replace-sibling-gate/index': <template>
      <ReplaceSiblingHop @to="/replace-sibling-gate/target" />
    </template>,
    'template:replace-sibling-gate/target': ReplaceSiblingGateTarget,
  },
};
