import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { request } from "node:https";
import { readFile } from "node:fs/promises";

const { chromium } = createRequire(
  new URL("../../4stage/apps/cms/package.json", import.meta.url),
)("@playwright/test");

const password = process.env.REHEARSAL_PASSWORD;
assert(password);
const auth = { Authorization: "Basic " + Buffer.from("manager:" + password).toString("base64") };

// Only the loopback probe skips verification of the disposable certificate.
function probe(domain, path, headers = {}, method = "GET") {
  return new Promise((resolve, reject) => {
    const host = domain + ".localhost";
    const req = request({
      host: "127.0.0.1", port: 38443, servername: host, path, method,
      rejectUnauthorized: false, headers: { ...headers, Host: host + ":38443" },
    }, (res) => {
      res.resume();
      resolve(res);
    });
    req.on("error", reject);
    req.end();
  });
}

assert.equal((await probe("smeta", "/leads")).statusCode, 401);
assert.equal((await probe("smeta", "/leads", auth)).statusCode, 200);
assert.equal((await probe("smeta", "/api/integration/bundles", auth)).statusCode, 404);
assert.equal((await probe("cms", "/api/pages/public-index")).statusCode, 200);
assert.equal((await probe("www.stage", "/?a=1")).headers.location, "https://stage.localhost:38443/?a=1");
console.log("TLS, CMS, manager authentication, private API and www redirect OK");

const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH });
try {
  const editor = await browser.newPage({ ignoreHTTPSErrors: true });
  const cms = "https://cms.localhost:38443";
  await editor.goto(cms + "/api/pages/public-index");
  const image = await readFile(new URL("../../4stage/apps/web/public/logo_new.png", import.meta.url));
  const media = await editor.evaluate(async ({ password, bytes }) => {
    const login = await fetch("/api/users/login", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email: "editor@example.com", password }),
    });
    if (!login.ok) throw new Error("CMS login " + login.status);
    const data = new FormData();
    data.append("_payload", JSON.stringify({ alt: "Локальная проверка" }));
    data.append("file", new Blob([Uint8Array.from(bytes)], { type: "image/png" }), "test.png");
    const upload = await fetch("/api/media", { method: "POST", body: data });
    if (!upload.ok) throw new Error("Media upload " + upload.status);
    const { doc } = await upload.json();
    const response = await fetch(doc.url, { credentials: "omit" });
    return [response.status, (await response.arrayBuffer()).byteLength];
  }, { password, bytes: Array.from(image) });
  assert.deepEqual(media, [200, image.length]);
  console.log("CMS login, S3 upload and public media OK");
  for (const [index, width] of [1280, 390].entries()) {
    const page = await browser.newPage({ ignoreHTTPSErrors: true, viewport: { width, height: 900 } });
    page.setDefaultTimeout(10000);
    await page.goto("https://stage.localhost:38443/", { waitUntil: "networkidle" });
    const form = page.locator("form").nth(index);
    await form.locator("input").first().fill("Проверка Docker " + width);
    await form.locator("[type=tel]").fill("+79991234567");
    if (index) await form.locator("textarea").first().fill("Локальная проверка");
    await form.locator("[type=checkbox]").evaluate(el => el.click());
    const posted = page.waitForResponse(r => r.url().endsWith("/api/lead"));
    await form.locator("[type=submit]").click();
    const res = await posted;
    assert.equal(res.status(), 200, await res.text());
    const body = res.request().postDataJSON();
    const blocked = await page.evaluate(async input => {
      const response = await fetch("/api/lead", {
        method: "POST", headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ ...input, requestId: crypto.randomUUID() }),
      });
      return response.status;
    }, body);
    assert.equal(blocked, 429);
    const manager = await browser.newPage({
      ignoreHTTPSErrors: true, httpCredentials: { username: "manager", password },
    });
    await manager.goto("https://smeta.localhost:38443/leads/" + body.requestId);
    await manager.getByText("Проверка Docker " + width, { exact: true }).first().waitFor({ timeout: 8000 });
    await manager.getByText(/ID комплекта/).first().waitFor({ timeout: 4000 });
    console.log(body.formVariant, width, "lead, bundle and session limit OK");
  }
} finally {
  await browser.close();
}
for (let i = 1; i <= 16; i++) {
  const res = await probe("stage", "/api/lead-session", { "X-Real-IP": "192.0.2." + i }, "POST");
  if (res.statusCode === 429) {
    assert.equal(res.headers["retry-after"], "20");
    console.log("Shared proxy budget OK");
    break;
  }
  assert.equal(res.statusCode, 204);
  assert(i < 16);
}
