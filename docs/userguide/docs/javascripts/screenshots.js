/*
 * Adds a caption under every picture and video, saying that the application may look different by now.
 */
(function () {
  "use strict";

  function addCaption(element, text) {
    var caption = document.createElement("span");
    caption.className = "scrite-caption";
    caption.textContent = "Scrite is evolving rapidly, so your screen may look different from " + text + ".";
    element.insertAdjacentElement("afterend", caption);
  }

  document.querySelectorAll(".md-typeset img").forEach(function (img) {
    addCaption(img, "this picture");
  });

  document.querySelectorAll(".md-typeset iframe").forEach(function (video) {
    addCaption(video.parentElement, "what you see in this video");
  });
})();
