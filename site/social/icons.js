(() => {
  const acts = { reply: "message-circle", like: "heart", bookmark: "bookmark", share: "share" };
  function paint() {
    if (!window.lucide) return;
    document.querySelectorAll(".post-actions").forEach(row => {
      if (row.dataset.done) return;
      row.dataset.done = 1;
      for (const [action, icon] of Object.entries(acts)) {
        const b = row.querySelector('[data-action="' + action + '"]');
        if (!b) continue;
        b.querySelector("span").innerHTML = '<i data-lucide="' + icon + '"></i>';
        b.setAttribute("aria-label", action);
        row.append(b); // X order: reply, like, bookmark, share
      }
      row.insertAdjacentHTML("beforeend", '<button class="action hide" aria-label="Not interested" title="Not interested"><i data-lucide="x"></i></button>');
    });
    if (document.querySelector("i[data-lucide]")) lucide.createIcons();
  }
  window.renderIcons = paint; // app.js calls this; it was never defined
  new MutationObserver(paint).observe(document.documentElement, { childList: true, subtree: true });
  document.addEventListener("click", e => {
    const x = e.target.closest(".hide");
    if (x) x.closest(".post").remove(); // hides until the feed reloads
  });
  paint();
})();
