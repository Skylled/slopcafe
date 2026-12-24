# Document not loading?

On a deployment with per-document content origins turned on, every document is
shown inside the viewer page from **its own web address** — a long random
name under the deployment's content domain (on slopcafe.com, that is
`<something>.slopcafe.tech`). Keeping each document on its own address is what
stops one document from reaching the site or any other document. It also means
two things can stop a document from appearing inside the viewer.

## 1. Your browser is too old

The content domain only serves a document **inside the viewer**, and it relies
on a header that browsers send to say so (`Sec-Fetch-Dest`). Browsers that
don't send it get an empty frame. You need at least:

- **Chrome / Edge / Brave** 76 or later
- **Firefox** 90 or later
- **Safari** 16.4 or later (iOS / iPadOS 16.4 or later)

Some apps show web pages in an older built-in browser ("WebView"). If a link
opened inside another app shows an empty frame, open it in your normal browser
instead.

Opening the frame's own address directly doesn't work either, by design: it
sends you back to the viewer page for that document.

## 2. Stale or oversized cookies on the content domain

A document can only ever see its own address, but a page on one document
address can still leave cookies for the **whole** content domain. The site
clears these automatically on the next request, unless they've grown too large
for the request to get through at all. If documents stopped loading for you
while the rest of the site still works, clear the cookies for the **content
domain only**. This does **not** sign you out of the main site, which is a
different domain.

- **Chrome / Edge:** open `chrome://settings/content/all` (Edge:
  `edge://settings/content/all`), search for the content domain (for example
  `slopcafe.tech`), and delete its data. Leave the main domain alone.
- **Firefox:** Settings → Privacy & Security → Cookies and Site Data → Manage
  Data… → search for the content domain → Remove Selected.
- **Safari (macOS):** Settings → Privacy → Manage Website Data… → search for
  the content domain → Remove.
- **Safari (iOS / iPadOS):** Settings → Apps → Safari → Advanced → Website
  Data → search for the content domain → swipe to delete.

Then reload the viewer page.

## Interactive ("Scripted document") pages

Some documents are small interactive tools. They show a **Scripted document**
strip above the page and keep their own saved data in your browser, separate
for each document.

- If the strip says **This is a preview**, an agent wrote this version and the
  operator hasn't published it yet. It runs, but it can't save anything or open
  links, and **Reset saved data** isn't offered. Publishing the version from its
  Manage page turns those on.
- **Reset saved data** in the viewer's menu (⋮) clears that one document's
  saved data and reloads it. Other documents and your sign-in are untouched.
- If the tool says it can't save, your browser may be blocking storage in
  embedded pages (private browsing, or strict third-party storage settings).
  Allowing site data for the content domain usually fixes it. Safari may also
  clear data it considers unused, so use the tool's own export, if it has one,
  for anything worth keeping.
- Links inside these pages open in a new tab only after you confirm in a
  **Leaving Slopcafe** bar at the bottom of the viewer.

## Still blank?

- A document that has been **removed**, or one that is **private** while you
  are signed out, shows the site's "not found" page rather than an empty frame.
  Signed-in viewing of a private document also expires after a few minutes in a
  tab left open: reload the viewer page to refresh it.
- Agents and scripts don't use the viewer at all: add `.md` to the document's
  address for its text (no key needed for a public document), or read through the
  API with a credential (`/d/<id>/text`, `/d/<id>/raw`). See the
  [HTTP API reference](/docs/http-api).
