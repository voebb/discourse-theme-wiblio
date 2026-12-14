import { tracked } from "@glimmer/tracking";
import { registerDestructor } from "@ember/destroyable";
import Service, { service } from "@ember/service";

class CategoryActivity {
  @tracked hasUpdates;
  subscribers = 0;

  constructor(hasUpdates) {
    this.hasUpdates = hasUpdates;
  }
}

export default class WiblioSidebarActivity extends Service {
  @service currentUser;
  @service topicTrackingState;

  #categories = new Map();
  #trackingCallbackId;

  willDestroy() {
    this.#stopTracking();
    super.willDestroy(...arguments);
  }

  subscribe(subscriber, categoryId) {
    categoryId = Number(categoryId);
    if (!this.currentUser || !Number.isInteger(categoryId) || categoryId <= 0) {
      return;
    }

    let activity = this.#categories.get(categoryId);
    if (!activity) {
      activity = new CategoryActivity(this.#hasUpdates(categoryId));
      this.#categories.set(categoryId, activity);
    }
    activity.subscribers++;

    this.#trackingCallbackId ??= this.topicTrackingState.onStateChange(() => {
      for (const [id, entry] of this.#categories) {
        const hasUpdates = this.#hasUpdates(id);
        if (entry.hasUpdates !== hasUpdates) {
          entry.hasUpdates = hasUpdates;
        }
      }
    });

    registerDestructor(subscriber, () => {
      activity.subscribers--;
      if (activity.subscribers === 0) {
        this.#categories.delete(categoryId);
        if (this.#categories.size === 0) {
          this.#stopTracking();
        }
      }
    });

    return activity;
  }

  #hasUpdates(categoryId) {
    return this.topicTrackingState.countNewAndUnread({ categoryId }) > 0;
  }

  #stopTracking() {
    if (this.#trackingCallbackId !== undefined) {
      this.topicTrackingState.offStateChange(this.#trackingCallbackId);
      this.#trackingCallbackId = undefined;
    }
  }
}
