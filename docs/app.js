document.addEventListener("DOMContentLoaded", () => {
  const liveRegion = document.getElementById("live-status");

  document.querySelectorAll("[data-copy-target]").forEach((button) => {
    button.addEventListener("click", async () => {
      const targetId = button.getAttribute("data-copy-target");
      const target = targetId ? document.getElementById(targetId) : null;
      if (!target) return;

      const text = target.textContent?.trim() || "";
      if (!text) return;

      try {
        await navigator.clipboard.writeText(text);
        const original = button.textContent;
        button.textContent = "Copied!";
        if (liveRegion) {
          liveRegion.textContent = "Install command copied to clipboard.";
        }
        window.setTimeout(() => {
          button.textContent = original || "Copy";
        }, 1800);
      } catch {
        if (liveRegion) {
          liveRegion.textContent = "Clipboard unavailable. Select and copy the command manually.";
        }
      }
    });
  });
});
