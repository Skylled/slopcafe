// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/** Every mode: math typeset as native MathML (docs/design/math-support-design.md),
 *  and its Markdown twin. */

import { APP, docFrame } from "../harness.mjs";

export const name = "math";
export const modes = ["scripts", "content-origin", "single-domain"];

const TEX = ["$y = ax^2 + bx + c$", "$E = mc^2$", "$$x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}$$", "\\sum_{i=1}^{n}"];

/** Geometry and colour, read from what the browser laid out. */
const measure = (frame) =>
  frame.evaluate(() => {
    const box = (e) => e.getBoundingClientRect();
    const all = [...document.querySelectorAll("math")];
    const frac = document.querySelector("math[display=block] mfrac");
    const root = frac.querySelector("msqrt");
    const sup = [...document.querySelectorAll("msup")].find((e) => e.closest("math").textContent.startsWith("E"));
    const block = document.querySelector("math[display=block]");
    const col = (e) => getComputedStyle(e).color;
    const lum = (c) => c.match(/[\d.]+/g).slice(0, 3).reduce((a, n) => a + Number(n), 0) / 765;
    const bad = [...document.querySelectorAll("code.math-unrendered")];
    return {
      count: all.length,
      native: all.every((m) => m.namespaceURI === "http://www.w3.org/1998/Math/MathML"),
      sized: all.every((m) => box(m).width > 5 && box(m).height > 8),
      fractionStacked: box(frac.children[0]).bottom <= box(frac.children[1]).top + 0.5 && box(frac.children[0]).width > 0,
      rootTallerThanItsContent: box(root).height >= box(root.firstElementChild).height && box(root).left < box(root.firstElementChild).left,
      raised: box(sup.children[1]).bottom < box(sup.children[0]).bottom && box(sup.children[1]).left >= box(sup.children[0]).right - 1,
      smaller: box(sup.children[1]).height < box(sup.children[0]).height,
      displayOnItsOwnLine: getComputedStyle(block).display === "block math",
      texHidden: [...document.querySelectorAll("annotation")].every((a) => box(a).width === 0 && box(a).height === 0),
      unrendered: bad.map((e) => [e.textContent, box(e).width > 0, e.title.length > 0]),
      prose: document.body.innerText.includes("It costs $5 to $10."),
      followsTheme: col(sup.children[0]) === col(document.querySelector("p")),
      contrast: Math.abs(lum(col(sup.children[0])) - lum(getComputedStyle(document.body).backgroundColor)),
      textIsLight: lum(col(sup.children[0])) > 0.5,
    };
  });

export async function run({ checks: c, mode, ids, api, openAs, shot }) {
  const t = (s) => `${mode}: ${s}`;
  for (const [kind, id] of [["static", ids.mathMd], ["scripted", ids.mathScriptedMd]]) {
    const { page, marks, close } = await openAs("anonymous", `/d/${id}`);
    for (const scheme of ["light", "dark"]) {
      await page.emulateMedia({ colorScheme: scheme });
      const { contrast, textIsLight, ...rest } = await measure(await docFrame(page));
      c.eq(t(`math/${kind}/${scheme}: laid out as mathematics by the browser`), rest, {
        count: 5, native: true, sized: true, fractionStacked: true, rootTallerThanItsContent: true, raised: true, smaller: true,
        displayOnItsOwnLine: true, texHidden: true, unrendered: [["$\\nosuchcommand{q}$", true, true]], prose: true, followsTheme: true,
      });
      c.ok(t(`math/${kind}/${scheme}: formulas are ${scheme === "dark" ? "light on dark" : "dark on light"}`), textIsLight === (scheme === "dark") && contrast > 0.5, { contrast, textIsLight });
      if (mode === "scripts") await shot(page, `math-${kind}-${scheme}`);
    }
    const ran = kind === "scripted" && mode === "scripts";
    c.eq(t(`math/${kind}: ${ran ? "its script runs beside the formulas" : "no script runs"}`), marks.get("ran").length > 0, ran);

    // The agent face: the same formulas, as the TeX they were written in.
    const text = await api.request("GET", `/d/${id}/text`, { headers: { authorization: `Bearer ${ids.agentKey}` } });
    c.eq(t(`math/${kind}: /text gives the TeX back`), [text.status, TEX.filter((x) => !text.text.includes(x)), text.text.includes("<math")], [200, [], false]);

    const twin = `${APP}/d/${id}.md`;
    c.eq(t(`math/${kind}: rel=alternate names the Markdown twin`), await page.locator('link[rel="alternate"][type="text/markdown"]').getAttribute("href"), twin);
    await page.locator("details.menu summary").click();
    await Promise.all([page.waitForURL(twin), page.getByRole("menuitem", { name: "Markdown" }).click()]);
    await page.reload(); // see everywhere.mjs
    const seen = await page.evaluate(() => ({ html: document.contentType === "text/html", math: document.querySelectorAll("math, h1").length, text: document.body.innerText }));
    c.eq(t(`math/${kind}: the menu's Markdown page shows the formulas as text`), [seen.html, seen.math, TEX.filter((x) => !seen.text.includes(x))], [false, 0, []]);
    await close();
  }
}
