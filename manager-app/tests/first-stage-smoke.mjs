import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { createRequire } from "node:module";

// Opt in only on a disposable local stack. This publishes a new page per run.
export async function checkForms({ base, directus, directusAuth, json, requiredEnv, cms, site }) {
  const { chromium } = createRequire(
    new URL("../../../4stage/apps/cms/package.json", import.meta.url),
  )("@playwright/test");
  const login = await json(cms + "/api/users/login", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      email: requiredEnv("CMS_TEST_EMAIL"),
      password: requiredEnv("CMS_TEST_PASSWORD"),
    }),
  });
  const headers = { Authorization: "JWT " + login.token, "Content-Type": "application/json" };
  const catalogue = cms + "/api/pages/make-smeta-bundles";
  const { items } = await json(catalogue, { headers });
  const [wedding, backline] = await Promise.all(
    ["wedding_50_150_dj_basic", "backline_basic"].map((code) =>
      json(catalogue + "?id=" + items.find((b) => b.code === code).id, { headers }),
    ),
  );
  const slug = "acceptance-" + randomUUID();
  const layout = [
    { blockType: "shortCta", bundleId: wedding.id },
    { blockType: "leadForm", bundleId: backline.id },
    { blockType: "shortCta" },
    { blockType: "leadForm" },
    { blockType: "proposalForm", bundle: wedding },
    { blockType: "proposalForm", bundle: backline, reviewRider: true },
  ];
  const { doc } = await json(
    cms + "/api/pages",
    {
      headers,
      method: "POST",
      body: JSON.stringify({ slug, title: "Проверка форм", layout, _status: "published" }),
    },
    201,
  );
  const url = site + "/" + slug;
  const publicPage = await json(cms + "/api/pages/" + doc.id);
  assert(!publicPage.layout.slice(0, 4).some((block) => "bundleId" in block));
  const read = async (path) =>
    (await json(directus + "/items/" + path, { headers: directusAuth })).data;
  const drafts = (id) => read("estimates?filter[website_request_id][_eq]=" + id);
  const record = (id) => read("website_estimate_requests/" + id);
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH });
  try {
    async function open(width) {
      const page = await browser.newPage({ viewport: { width, height: 900 } });
      page.setDefaultTimeout(10000);
      const ready = page.waitForResponse((r) => r.url() === site + "/api/lead-session");
      assert.equal((await page.goto(url)).status(), 200);
      assert.equal((await ready).status(), 204);
      assert.equal(await page.locator("form").count(), 6);
      assert(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
      return page;
    }
    const pages = await Promise.all([1280, 390, 390, 1280].map(open));
    const updated = doc.layout.map((block, i) =>
      i < 2 ? { ...block, bundleId: i ? wedding.id : backline.id } : block,
    );
    await json(cms + "/api/pages/" + doc.id, {
      headers,
      method: "PATCH",
      body: JSON.stringify({ layout: updated, _status: "published" }),
    });
    const leads = [];
    async function submit(page, i, expected, loseResponse = false) {
      const proposal = i === 4 || i === 5;
      const extended = i === 1 || i === 3;
      const form = page.locator("form").nth(i);
      const name = "Тест A12 " + i;
      await form.locator("input").first().fill(name);
      await form.locator("[type=tel]").fill("+79991234567");
      if (extended || i === 4) await form.locator("textarea").first().fill("Музыкальный вечер");
      if (extended) {
        await form.locator("textarea").nth(1).fill("Свет, звук");
        await form.locator("[type=date]").fill("2027-08-12");
        await form.locator("[placeholder^=Адрес]").fill("Тестовая площадка");
      }
      if (i === 5) await form.locator("[name=rider]").fill("Тестовый райдер");
      await form.locator("[type=checkbox]").evaluate((el) => el.click());
      const path = site + (proposal ? "/api/proposal-lead" : "/api/lead");
      const click = () => form.locator("[type=submit]").click();
      let lost;
      if (loseResponse) {
        await page.route(
          path,
          async (route) => {
            const accepted = await route.fetch();
            assert.equal(accepted.status(), 200);
            lost = route.request().postDataJSON();
            await route.abort();
          },
          { times: 1 },
        );
        await click();
        await form.getByRole("alert").waitFor();
        assert.equal(await form.locator("input").first().inputValue(), name);
      }
      const response = page.waitForResponse((r) => r.url() === path);
      await click();
      const result = await response;
      assert.equal(result.status(), 200, await result.text());
      assert.deepEqual(await result.json(), { ok: true });
      const input = result.request().postDataJSON();
      if (lost) assert.deepEqual(input, lost);
      await page
        .getByRole("status")
        .filter({ hasText: /Заявка/ })
        .waitFor();
      const id = input.requestId;
      const row = await record(id);
      const p = row.payload;
      assert.equal(p.customerName, name);
      assert.equal(p.bundleId, expected?.id);
      assert.equal(row.form_variant, proposal ? "proposal" : extended ? "extended" : "short");
      const events = await read("website_lead_events?filter[lead_id][_eq]=" + id);
      assert.equal(events.length, 1);
      assert.equal(events[0].sent_at, null);
      const estimates = await drafts(id);
      if (proposal) {
        assert.deepEqual(p.items, expected.items);
        assert.equal(p.proposal.url, url);
        if (i === 5) assert.equal(p.rider, "Тестовый райдер");
        assert.equal(estimates.length, 1);
        assert.equal(estimates[0].status, "draft");
        const pdf = await fetch(base + "/api/estimates/" + estimates[0].id + "/export/pdf");
        assert.equal(
          Buffer.from(await pdf.arrayBuffer())
            .subarray(0, 4)
            .toString(),
          "%PDF",
        );
      } else {
        assert.equal(estimates.length, 0);
        assert.equal(row.status, "new");
        assert.equal(p.pageUrl, url);
        assert.equal(p.pageId, String(doc.id));
        assert.equal(p.phone, "+79991234567");
        assert.equal(p.consent, true);
        assert.equal(row.bundle_status, expected ? "captured" : "none");
        if (expected) assert.deepEqual(row.bundle_snapshot.items, expected.items);
        if (extended) {
          assert.equal(p.description, "Музыкальный вечер");
          assert.deepEqual(p.equipment, ["Свет", "звук"]);
          assert.equal(p.venue, "Тестовая площадка");
          assert.equal(p.eventDate, "2027-08-12");
        }
        const blocked = await page.evaluate(
          async (data) => {
            const res = await fetch("/api/lead", {
              method: "POST",
              headers: { "content-type": "application/json" },
              body: JSON.stringify(data),
            });
            return [res.status, Number(res.headers.get("retry-after"))];
          },
          { ...input, requestId: randomUUID() },
        );
        assert.equal(blocked[0], 429);
        assert(blocked[1] > 0 && blocked[1] <= 300);
        const manager = await browser.newPage({ viewport: page.viewportSize() });
        await manager.goto(base + "/leads/" + id);
        await manager.getByText(name, { exact: true }).first().waitFor({ timeout: 5000 });
        await manager.close();
      }
      console.log("Verified", row.form_variant, row.bundle_status, id);
      return id;
    }
    for (const [index, page] of pages.entries()) {
      leads.push(await submit(page, index, [wedding, backline][index], index === 1));
    }
    await submit(await open(390), 0, backline);
    for (const i of [4, 5])
      await submit(await open(i === 4 ? 1280 : 390), i, i === 4 ? wedding : backline);
    const tabs = await Promise.all(
      [1280, 390].map(async (width) => {
        const tab = await browser.newPage({ viewport: { width, height: 850 } });
        tab.setDefaultTimeout(10000);
        await tab.goto(base + "/leads/" + leads[1], { waitUntil: "networkidle" });
        return tab;
      }),
    );
    await Promise.all(
      tabs.map(async (tab) => {
        await tab.getByRole("button", { name: "Создать смету" }).click();
        await tab.waitForURL("**/estimates/*");
      }),
    );
    assert.equal(tabs[0].url(), tabs[1].url());
    const linked = await drafts(leads[1]);
    assert.equal(linked.length, 1);
    assert.equal(linked[0].status, "draft");
    assert.equal(tabs[0].url(), base + "/estimates/" + linked[0].id);
    console.log("First Stage → Make Smeta OK", url, tabs[0].url());
  } finally {
    await browser.close();
  }
}
