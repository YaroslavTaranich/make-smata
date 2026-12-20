import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { readFile } from "node:fs/promises";
import { createHash } from "node:crypto";

const { chromium } = createRequire(new URL("../../4stage/apps/cms/package.json", import.meta.url))("@playwright/test");
const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH });
const hash = bytes => createHash("sha256").update(bytes).digest("hex");
try {
  const page = await browser.newPage({ ignoreHTTPSErrors: true });
  page.setDefaultTimeout(10000);
  const port = process.env.PREVIEW_HTTPS || "39443";
  assert(["39443", "40443"].includes(port));
  const cms = "https://cms.localhost:" + port;
  const media = await page.goto(cms + "/api/media?limit=100");
  assert.equal(media.status(), 200);
  const { docs } = await media.json();
  assert.equal(docs.length, 3);
  for (const { filename } of docs) {
    assert.match(filename, /^[\w-]+\.webp$/);
    const original = await readFile(new URL("../.local/content-export/media/" + filename, import.meta.url));
    const image = await page.goto(cms + "/api/media/file/" + filename);
    assert.equal(image.status(), 200);
    assert.match(image.headers()["content-type"], /^image\/webp/);
    assert.equal(hash(await image.body()), hash(original));
  }
  for (const width of [1280, 390]) {
    await page.setViewportSize({ width, height: 850 });
    for (const path of ["/", "/zvuk", "/svet", "/scena"]) {
      const response = await page.goto("https://stage.localhost:" + port + path, { waitUntil: "networkidle" });
      assert.equal(response.status(), 200);
      assert.equal(await page.locator("form").count(), 1);
      assert.equal(await page.locator("form textarea").count(), path === "/" ? 0 : 2);
      assert(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
      assert.equal(await page.locator('img[src*="http://cms:3000"]').count(), 0);
      console.log("Verified page", width, path);
    }
  }
  const admin = await browser.newPage({
    ignoreHTTPSErrors: true,
    httpCredentials: { username: "manager", password: process.env.REHEARSAL_PASSWORD },
  });
  for (const path of ["/leads", "/bundles", "/estimates"]) {
    assert.equal((await admin.goto("https://smeta.localhost:" + port + path)).status(), 200);
  }
  console.log("Imported media, site and manager verified without sending leads");
} finally {
  await browser.close();
}
