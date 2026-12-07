{{flutter_js}}
{{flutter_build_config}}

// If the host page contains an <emi-calculator> element, render the app
// inside it (embedded web component). Otherwise render full page.
const host = document.querySelector('emi-calculator');

_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine(
      host ? { hostElement: host } : {}
    );
    await appRunner.runApp();
  },
});
