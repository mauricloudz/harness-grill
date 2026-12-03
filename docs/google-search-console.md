# Indexing Harness Grill on GitHub Pages & Google Search Console

## 1. Enable GitHub Pages (`docs/` on `main`)

Via GitHub UI:
1. Open **Settings → Pages** in `https://github.com/mauricloudz/harness-grill`.
2. Under **Build and deployment → Source**, choose **Deploy from a branch**.
3. Select branch **`main`** and folder **`/docs`**, then click **Save**.
4. Wait ~1–2 minutes and verify `https://mauricloudz.github.io/harness-grill/` returns HTTP 200.

Or via GitHub CLI after pushing `main`:
```bash
gh api --method POST repos/mauricloudz/harness-grill/pages \
  -f source[branch]=main \
  -f source[path]=/docs
```

## 2. Register in Google Search Console

1. Open [Google Search Console](https://search.google.com/search-console).
2. Click **Add property** → choose **URL prefix** and enter:
   `https://mauricloudz.github.io/harness-grill/`
3. Choose **HTML file** or **HTML tag** verification:
   - **HTML tag (fastest):** Copy the `<meta name="google-site-verification" content="..." />` tag into `docs/index.html` inside `<head>`, commit (`docs: add search console verification meta`), push to `main`, and click **Verify**.
   - **HTML file:** Save the provided `google*.html` file inside `docs/`, commit, push, and click **Verify**.
4. In the left sidebar, open **Sitemaps**, submit:
   `sitemap.xml`
   (resolves to `https://mauricloudz.github.io/harness-grill/sitemap.xml`).
5. Use **URL Inspection** on `https://mauricloudz.github.io/harness-grill/` and click **Request Indexing**.

## 3. Verify Social Previews & Rich Results

- **Rich Results Test:** https://search.google.com/test/rich-results (validates `SoftwareApplication` + `FAQPage` JSON-LD).
- **GitHub Social Preview:** In GitHub **Settings → General → Social preview**, upload `assets/og-image.png` so repo links on X/LinkedIn/Discord show the MS Paint card too.
