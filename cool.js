/* The Book — cool effects: starfield, reading progress, scroll reveal */
(function () {
  "use strict";

  // ---- Twinkling starfield ----
  function makeStars() {
    var field = document.createElement("div");
    field.className = "starfield";
    var w = window.innerWidth || document.documentElement.clientWidth || 1280;
    var h = window.innerHeight || document.documentElement.clientHeight || 800;
    var count = Math.max(80, Math.min(150, Math.round(w * h / 9000)));
    var html = "";
    for (var i = 0; i < count; i++) {
      var size = (Math.random() * 2 + 0.5).toFixed(2);
      var x = (Math.random() * 100).toFixed(2);
      var y = (Math.random() * 100).toFixed(2);
      var op = (Math.random() * 0.6 + 0.3).toFixed(2);
      var dur = (Math.random() * 3 + 1.5).toFixed(2);
      html +=
        '<span class="star" style="width:' + size + "px;height:" + size + "px;left:" +
        x + "%;top:" + y + "%;--op:" + op + ";--dur:" + dur + 's"></span>';
    }
    field.innerHTML = html;
    document.body.insertBefore(field, document.body.firstChild);
  }

  // ---- Reading progress bar ----
  function makeProgress() {
    var bar = document.createElement("div");
    bar.className = "progress-bar";
    document.body.appendChild(bar);
    function update() {
      var h = document.documentElement;
      var max = h.scrollHeight - h.clientHeight;
      var pct = max > 0 ? (h.scrollTop || document.body.scrollTop) / max * 100 : 0;
      bar.style.width = pct + "%";
    }
    window.addEventListener("scroll", update, { passive: true });
    window.addEventListener("resize", update);
    update();
  }

  // ---- Scroll reveal ----
  function makeReveal() {
    var targets = document.querySelectorAll(
      ".card, .chapter, .wisdom-card, .teaching, .texts-list li, .toc, .intro, .lesson"
    );
    if (!("IntersectionObserver" in window)) {
      targets.forEach(function (t) { t.classList.add("visible"); });
      return;
    }
    targets.forEach(function (t) { t.classList.add("reveal"); });
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) {
        if (e.isIntersecting) { e.target.classList.add("visible"); io.unobserve(e.target); }
      });
    }, { threshold: 0.12 });
    targets.forEach(function (t) { io.observe(t); });
  }

  function init() { makeStars(); makeProgress(); makeReveal(); }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else { init(); }
})();
