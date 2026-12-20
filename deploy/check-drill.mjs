// D8 only. Submit to the disposable loopback deployment, never to a public host.
import assert from "node:assert/strict";
import { createRequire } from "node:module";

const { chromium } = createRequire(new URL("../../4stage/apps/cms/package.json", import.meta.url))("@playwright/test");
const password = process.env.REHEARSAL_PASSWORD;
assert(password && process.env.PREVIEW_HTTPS === "40443");
const variant = process.argv[2];
assert(["short", "extended", "verify"].includes(variant));
const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH });
const name = key => "D8 " + key + " " + process.env.EDGE_NETWORK;
try {
  const manager = await browser.newPage({
    ignoreHTTPSErrors: true,
    httpCredentials: { username: "manager", password },
  });
  manager.setDefaultTimeout(15000);
  if (variant !== "verify") {
    const short = variant === "short";
    const page = await browser.newPage({
      ignoreHTTPSErrors: true, viewport: { width: short ? 390 : 1280, height: 900 },
    });
    page.setDefaultTimeout(15000);
    const host = "https://smeta.localhost:40443";
    assert.equal((await page.goto(host + "/leads")).status(), 401);
    assert.equal((await manager.goto(host + "/api/integration/bundles")).status(), 404);
    await page.goto("https://stage.localhost:40443/" + (short ? "" : "zvuk"), { waitUntil: "networkidle" });
    const form = page.locator("form");
    await form.locator("input").first().fill(name(variant));
    await form.locator("[type=tel]").fill("+79991234567");
    if (!short) await form.locator("textarea").first().fill("Локальная проверка D8");
    await form.locator("[type=checkbox]").evaluate(el => el.click());
    const posted = page.waitForResponse(r => r.url().endsWith("/api/lead"));
    await form.locator("[type=submit]").click();
    const response = await posted;
    assert.equal(response.status(), 200, await response.text());
    const body = response.request().postDataJSON();
    assert.equal(body.formVariant, variant);
    const retry = await page.evaluate(async input => {
      const res = await fetch("/api/lead", {
        method: "POST", headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ ...input, requestId: crypto.randomUUID() }),
      });
      return res.status;
    }, body);
    assert.equal(retry, 429);
    await manager.goto(host + "/leads/" + body.requestId);
    await manager.getByText(name(variant), { exact: true }).first().waitFor();
    console.log(variant, "accepted, repeat blocked, manager card verified");
  } else {
    await manager.goto("https://smeta.localhost:40443/leads");
    for (const key of ["short", "extended"]) {
      await manager.getByText(name(key), { exact: true }).first().waitFor();
    }
    console.log("Both requests visible after rollback");
  }
} finally {
  await browser.close();
}
