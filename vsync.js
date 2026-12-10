addToLibrary({
  pogema_web_speed: () => Module.pogemaSpeed | 0,
  puf_web_vsync__async: true,
  puf_web_vsync: () => Asyncify.handleSleep(wakeUp => window.pogemaNextFrame(wakeUp)),
});
