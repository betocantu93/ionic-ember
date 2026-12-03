/** `react-router/test/base/src/pages/nested-params/NestedParams.tsx`. */
import {
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButton,
  IonLabel,
} from 'ionic-ember';
import type { TOC } from '@ember/component/template-only';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import Route from '@ember/routing/route';
import { redirectTo } from '../routes.ts';
import type { Feature } from './index.gts';

/** Every page below `user/:user_id` sees the parent's `userId` (`useParams` in React). */
type UserPage = TOC<{ Args: { model: { userId: string } } }>;

const userUrl = (userId: string, rest: string) =>
  `/nested-params/user/${userId}/${rest}`;
const pageId = (userId: string | undefined) =>
  `nested-params-user-${userId ?? 'missing'}`;

const NestedParamsRoot = <template>
  <IonPage data-pageid="nested-params-root">
    <IonHeader><IonToolbar><IonTitle>Nested Params</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonRouterOutlet id="nested-params-root-outlet" />
    </IonContent>
  </IonPage>
</template>;

const Landing = <template>
  <IonPage data-pageid="nested-params-landing">
    <IonHeader><IonToolbar><IonTitle>Select a User</IonTitle></IonToolbar></IonHeader>
    <IonContent class="ion-padding">
      <IonLabel>A nested route will try to read the parent :userId parameter.</IonLabel>
      <IonButton
        @routerLink="/nested-params/user/42/details"
        id="go-to-user-42"
        class="ion-margin-top"
      >Go to User 42 Details</IonButton>
      <IonButton
        @routerLink="/nested-params/user/99/details"
        id="go-to-user-99"
        class="ion-margin-top"
      >Go to User 99 Details</IonButton>
    </IonContent>
  </IonPage>
</template>;

const UserLayout: UserPage = <template>
  <IonPage data-pageid={{pageId @model.userId}}>
    <IonHeader><IonToolbar><IonTitle>User
          {{@model.userId}}</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonLabel data-testid="user-layout-param">Layout sees user:
        {{@model.userId}}</IonLabel>
      <IonRouterOutlet @ionPage={{true}} id="nested-params-user-outlet" />
    </IonContent>
  </IonPage>
</template>;

const UserDetails: UserPage = <template>
  <IonPage data-pageid="nested-params-details">
    <IonHeader><IonToolbar><IonTitle>Details</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonLabel data-testid="user-details-param">Details view user:
        {{@model.userId}}</IonLabel>
      <IonButton @routerLink="/nested-params" id="back-to-landing">Back to
        Landing</IonButton>
      <IonButton
        @routerLink={{userUrl @model.userId "settings"}}
        id="go-to-settings"
      >Go to Settings</IonButton>
      <IonButton
        @routerLink={{userUrl @model.userId "profile/edit"}}
        id="go-to-profile-edit"
      >Go to Profile Edit</IonButton>
    </IonContent>
  </IonPage>
</template>;

const ProfileLayout: UserPage = <template>
  <IonPage data-pageid="nested-params-profile-layout">
    <IonHeader><IonToolbar><IonTitle>Profile Layout</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonLabel data-testid="profile-layout-param">Profile layout user:
        {{@model.userId}}</IonLabel>
      <IonRouterOutlet @ionPage={{true}} id="nested-params-profile-outlet" />
    </IonContent>
  </IonPage>
</template>;

const ProfileEdit: UserPage = <template>
  <IonPage data-pageid="nested-params-profile-edit">
    <IonHeader><IonToolbar><IonTitle>Profile Edit</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonLabel data-testid="profile-edit-param">Profile edit user:
        {{@model.userId}}</IonLabel>
      <IonButton
        @routerLink={{userUrl @model.userId "profile/view"}}
        id="go-to-profile-view"
      >Go to Profile View</IonButton>
      <IonButton
        @routerLink={{userUrl @model.userId "details"}}
        id="back-to-details"
      >Back to Details</IonButton>
    </IonContent>
  </IonPage>
</template>;

const ProfileView: UserPage = <template>
  <IonPage data-pageid="nested-params-profile-view">
    <IonHeader><IonToolbar><IonTitle>Profile View</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonLabel data-testid="profile-view-param">Profile view user:
        {{@model.userId}}</IonLabel>
      <IonButton
        @routerLink={{userUrl @model.userId "profile/edit"}}
        id="back-to-profile-edit"
      >Back to Profile Edit</IonButton>
    </IonContent>
  </IonPage>
</template>;

const UserSettings: UserPage = <template>
  <IonPage data-pageid="nested-params-settings">
    <IonHeader><IonToolbar><IonTitle
        >Settings</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonLabel data-testid="user-settings-param">Settings view user:
        {{@model.userId}}</IonLabel>
      <IonButton @routerLink={{userUrl @model.userId "details"}}>Back to Details</IonButton>
    </IonContent>
  </IonPage>
</template>;

const USER = 'nested-params.user';

/** `:user_id` (Ember's lint wants snake case) read as React's `userId`. */
class UserRoute extends Route {
  model(params: { user_id: string }): { userId: string } {
    return { userId: params.user_id };
  }
}

/** Child routes: the user route's model. */
function userParamsRoute() {
  class UserParamsRoute extends Route {
    model(): unknown {
      return this.modelFor(USER);
    }
  }
  return UserParamsRoute;
}
const userParams = userParamsRoute();

export const nestedParams: Feature = {
  map() {
    this.route('nested-params', function () {
      this.route('user', { path: 'user/:user_id' }, function () {
        this.route('details');
        this.route('settings');
        this.route('profile', function () {
          this.route('edit');
          this.route('view');
        });
      });
    });
  },
  registrations: {
    'template:nested-params': NestedParamsRoot,
    'template:nested-params.index': Landing,
    'route:nested-params.user': UserRoute,
    'template:nested-params.user': UserLayout,
    'route:nested-params.user.index': redirectTo('nested-params.user.details'),
    'route:nested-params.user.details': userParams,
    'template:nested-params.user.details': UserDetails,
    'route:nested-params.user.settings': userParams,
    'template:nested-params.user.settings': UserSettings,
    'route:nested-params.user.profile': userParams,
    'template:nested-params.user.profile': ProfileLayout,
    'route:nested-params.user.profile.index': redirectTo(
      'nested-params.user.profile.edit',
    ),
    'route:nested-params.user.profile.edit': userParams,
    'template:nested-params.user.profile.edit': ProfileEdit,
    'route:nested-params.user.profile.view': userParams,
    'template:nested-params.user.profile.view': ProfileView,
  },
};
