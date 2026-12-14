export default function createForumScrollIntent() {
  let pending;
  let revision = 0;

  return {
    record(destination) {
      const click = { destination };
      pending = click;

      // Expire after click dispatch, whose listeners can have microtasks between them.
      setTimeout(() => {
        if (pending === click && !click.transition) {
          pending = undefined;
        }
      }, 0);
    },

    transitionStarted(transition) {
      revision++;

      if (!pending || pending.transition === transition) {
        return;
      }

      if (pending.transition || transition.isAborted) {
        pending = undefined;
        return;
      }

      const click = pending;
      click.transition = transition;
      Promise.resolve(transition).catch(() => {
        if (pending === click) {
          pending = undefined;
        }
      });
    },

    complete(destination) {
      const click = pending;
      pending = undefined;
      if (!click?.transition || click.destination !== destination) {
        return;
      }

      const completedRevision = revision;
      return () => revision === completedRevision;
    },
  };
}
