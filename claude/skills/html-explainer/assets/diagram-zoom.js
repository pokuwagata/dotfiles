function initDiagramZoom(root) {
  (root || document).querySelectorAll(".mermaid").forEach(function (container) {
    if (container.dataset.zoomInit) return;
    var svg = container.querySelector("svg");
    if (!svg) return;
    container.dataset.zoomInit = "1";

    var wrap = document.createElement("div");
    wrap.className = "diagram-zoom-wrap";
    var viewport = document.createElement("div");
    viewport.className = "diagram-zoom-viewport";

    container.parentNode.insertBefore(wrap, container);
    wrap.appendChild(viewport);
    viewport.appendChild(container);

    // 高さは wrap に入れた後（最終的な幅が確定した状態）で測る。
    // SVG は width:100% でアスペクト比を保って伸縮するため、幅の広い
    // .diagram-zoom-wrap に移動する前に測ると、移動後に実際の高さが
    // 大きくなり、枠が足りずに図の下側が見切れてしまう。
    var naturalHeight = svg.getBoundingClientRect().height || 300;
    viewport.style.height =
      Math.min(Math.max(naturalHeight + 32, 200), 1400) + "px";

    var toolbar = document.createElement("div");
    toolbar.className = "diagram-zoom-toolbar";
    toolbar.innerHTML =
      '<button type="button" data-action="in" title="拡大">+</button>' +
      '<button type="button" data-action="out" title="縮小">−</button>' +
      '<button type="button" data-action="reset" title="リセット">⟲</button>';
    wrap.appendChild(toolbar);

    var hint = document.createElement("div");
    hint.className = "diagram-zoom-hint";
    hint.textContent = "ドラッグで移動 / ホイールで拡大縮小";
    wrap.appendChild(hint);

    var scale = 1;
    var x = 0;
    var y = 0;
    var isDragging = false;
    var startX = 0;
    var startY = 0;

    function apply() {
      svg.style.transform =
        "translate(" + x + "px," + y + "px) scale(" + scale + ")";
    }

    function zoomBy(delta) {
      scale = Math.min(4, Math.max(0.4, scale + delta));
      apply();
    }

    toolbar.addEventListener("click", function (e) {
      var action =
        e.target.closest("button") && e.target.closest("button").dataset.action;
      if (action === "in") zoomBy(0.2);
      if (action === "out") zoomBy(-0.2);
      if (action === "reset") {
        scale = 1;
        x = 0;
        y = 0;
        apply();
      }
    });

    viewport.addEventListener(
      "wheel",
      function (e) {
        e.preventDefault();
        zoomBy(e.deltaY < 0 ? 0.1 : -0.1);
      },
      { passive: false },
    );

    viewport.addEventListener("mousedown", function (e) {
      isDragging = true;
      viewport.classList.add("dragging");
      startX = e.clientX - x;
      startY = e.clientY - y;
    });
    window.addEventListener("mousemove", function (e) {
      if (!isDragging) return;
      x = e.clientX - startX;
      y = e.clientY - startY;
      apply();
    });
    window.addEventListener("mouseup", function () {
      isDragging = false;
      viewport.classList.remove("dragging");
    });

    apply();
  });
}
