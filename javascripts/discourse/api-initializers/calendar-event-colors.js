import { registerDestructor } from "@ember/destroyable";
import { action } from "@ember/object";
import { apiInitializer } from "discourse/lib/api";
import observeCalendarEventColors from "../lib/calendar-event-colors.js";

export default apiInitializer((api) => {
  api.modifyClass(
    "component:full-calendar",
    (Superclass) =>
      class extends Superclass {
        @action
        async setupCalendar() {
          await super.setupCalendar(...arguments);
          if (this.isDestroying || this.isDestroyed || !this.calendar?.el) {
            return;
          }

          registerDestructor(
            this,
            observeCalendarEventColors(this.calendar.el)
          );
        }
      },
    { ignoreMissing: true }
  );
});
