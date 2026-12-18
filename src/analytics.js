(() => {
  const container = document.currentScript.dataset.container;
  const key = 'breakout-party:analytics';
  let choice;
  try { choice = localStorage.getItem(key); } catch {}

  function gtag() { window.dataLayer.push(arguments); }
  function forward({detail}) {
    gtag('event', detail.name, detail.params);
  }

  function enable() {
    window.dataLayer = window.dataLayer || [];
    gtag('consent', 'default', {
      analytics_storage: 'granted',
      ad_storage: 'denied', ad_user_data: 'denied', ad_personalization: 'denied'
    });
    // Keep cookies separate from other games on the same host.
    gtag('set', {cookie_prefix: 'breakout', cookie_domain: 'none'});
    gtag('js', new Date());
    const script = document.createElement('script');
    script.async = true;
    script.src = 'https://www.googletagmanager.com/gtm.js?id=' + container;
    document.head.append(script);
    window.addEventListener('game-event', forward);
  }

  function disable() {
    window.removeEventListener('game-event', forward);
    gtag('consent', 'update', {analytics_storage: 'denied'});
    try {
      for (const cookie of document.cookie.split('; ')) {
        const name = cookie.split('=')[0];
        if (name.startsWith('breakout_ga')) document.cookie = name + '=; Max-Age=0; Path=/';
      }
    } catch {}
    // Unload the tag and its automatic page measurement listeners.
    location.reload();
  }

  const settings = document.createElement('button');
  settings.id = 'privacy';
  settings.textContent = 'Privacy';
  const panel = document.createElement('dialog');
  panel.id = 'analytics';
  panel.setAttribute('aria-label', 'Analytics preferences');
  panel.innerHTML = `
    <span>Allow partycookies to measure visits, gameplay and scores?</span>
    <button value="no">Decline</button>
    <button value="yes">Allow</button>`;
  document.body.append(settings, panel);

  // The initial prompt is non-modal. Launching without a choice leaves tracking off.
  settings.onclick = () => {
    panel.close();
    panel.showModal();
  };
  panel.onclose = () => settings.blur();
  panel.onkeydown = settings.onkeydown = event => event.stopPropagation();
  panel.onclick = event => {
    if (event.target.tagName !== 'BUTTON') return;
    panel.close();
    const next = event.target.value;
    if (choice === next) return;
    try { localStorage.setItem(key, next); } catch {}
    if (next === 'yes') enable();
    else if (choice === 'yes') disable();
    choice = next;
  };
  if (choice === 'yes') enable();
  else if (choice !== 'no') panel.open = true;
})();
