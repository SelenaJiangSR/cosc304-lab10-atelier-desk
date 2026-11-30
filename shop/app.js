// Keep the sidebar in place while the main JSP content changes.
(function () {
  const pages = {
    'listprod.jsp': 'shop', 'product.jsp': 'shop',
    'myorders.jsp': 'orders',
    'showcart.jsp': 'cart', 'checkout.jsp': 'cart',
    'customer.jsp': 'account', 'login.jsp': 'account'
  };
  let currentRequest;

  function updateActive() {
    const page = location.pathname.split('/').pop();
    const active = pages[page];
    document.querySelectorAll('.side-nav a[data-section]').forEach(link => {
      const selected = link.dataset.section === active;
      link.classList.toggle('active', selected);
      if (selected) link.setAttribute('aria-current', 'page');
      else link.removeAttribute('aria-current');
    });
  }

  async function showPage(url, addHistory) {
    if (currentRequest) currentRequest.abort();
    const controller = new AbortController();
    currentRequest = controller;
    try {
      const response = await fetch(url, { credentials: 'same-origin', signal: controller.signal });
      if (!response.ok) throw new Error('Page unavailable');
      const html = await response.text();
      const page = new DOMParser().parseFromString(html, 'text/html');
      const next = page.querySelector('.workspace');
      const current = document.querySelector('.workspace');
      if (!next || !current || new URL(response.url).origin !== location.origin) throw new Error('Full navigation required');
      current.replaceWith(next);
      document.title = page.title;
      if (addHistory) history.pushState({}, '', response.url);
      updateActive();
      window.scrollTo(0, 0);
      const heading = next.querySelector('h1');
      if (heading) { heading.setAttribute('tabindex', '-1'); heading.focus({ preventScroll: true }); }
    } catch (error) {
      if (error.name !== 'AbortError') location.href = url;
    } finally {
      if (currentRequest === controller) currentRequest = null;
    }
  }

  document.addEventListener('click', event => {
    const link = event.target.closest('a[data-app-link]');
    if (!link || event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    const url = new URL(link.href);
    if (url.origin !== location.origin) return;
    event.preventDefault();
    showPage(url.href, true);
  });
  window.addEventListener('popstate', () => showPage(location.href, false));
  updateActive();
}());
