function applyThemeChrome() {
  const heading = document.getElementById("kc-page-title");
  const header = document.getElementById("kc-header-wrapper");

  if (header && !header.textContent.trim()) {
    header.textContent = "Janus";
  }

  const realm = header?.textContent?.trim();
  const page = heading?.textContent?.trim().replace(/\s+/g, " ");
  if (page) {
    document.title = realm ? `${page} · ${realm}` : page;
  }
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", applyThemeChrome);
} else {
  applyThemeChrome();
}
