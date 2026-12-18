(() => {
  const container = document.currentScript.dataset.container;
  const key = 'breakout-party:analytics';
  let choice;
  try {
    const saved = localStorage.getItem(key);
    if (saved === 'yes') choice = 'yes';
    if (saved === 'no') localStorage.removeItem(key); // Older builds persisted refusals.
  } catch {}
  try {
    if (sessionStorage.getItem(key) === 'no') choice = 'no';
  } catch {}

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
  // Focus the question so a launch key cannot choose either answer.
  panel.setAttribute('aria-labelledby', 'cookieQuestion');
  panel.setAttribute('aria-describedby', 'cookieDetails');
  panel.innerHTML = `
    <span id="cookieQuestion" tabindex="-1" autofocus>Allow partycookies to measure visits, gameplay and scores?</span>
    <span id="cookieDetails">If you allow cookies, we share this data with Google Analytics. You can change your choice under Privacy.</span>
    <button value="no">Decline</button>
    <button value="yes">Allow</button>`;
  document.body.append(settings, panel);

  settings.onclick = () => {
    panel.removeAttribute('closedby');
    panel.showModal();
  };
  panel.onclose = () => settings.blur();
  // The game's shortcuts listen on window, including when focus leaves a button.
  document.addEventListener('keydown', event => {
    if (panel.open && panel.hasAttribute('closedby') && event.key === 'Escape') event.preventDefault();
    if (panel.open || event.target === settings) event.stopPropagation();
  });
  panel.onclick = event => {
    if (event.target.tagName !== 'BUTTON') return;
    panel.close();
    const next = event.target.value;
    if (next === 'yes') {
      try { sessionStorage.removeItem(key); } catch {}
      try { localStorage.setItem(key, 'yes'); } catch {}
      if (choice !== 'yes') enable();
    } else {
      try { localStorage.removeItem(key); } catch {}
      try { sessionStorage.setItem(key, 'no'); } catch {}
      if (choice === 'yes') disable();
    }
    choice = next;
  };
  if (choice === 'yes') enable();
  else if (choice !== 'no') {
    panel.setAttribute('closedby', 'none');
    panel.showModal();
  }
})();
