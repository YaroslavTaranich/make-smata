import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";

function requiredEnv(name) {
  const value = process.env[name];
  assert.ok(value, `Set ${name} for the isolated integration environment`);
  return value;
}

function localUrl(name) {
  const url = new URL(requiredEnv(name));
  assert.ok(["127.0.0.1", "localhost"].includes(url.hostname), `${name} must be local`);
  return url.origin;
}

const base = localUrl("SMETA_TEST_URL");
const directus = localUrl("DIRECTUS_URL");
const auth = { authorization: `Bearer ${requiredEnv("FOURSTAGE_INTEGRATION_TOKEN")}` };
const login = await fetch(directus + "/auth/login", {
  method: "POST",
  headers: { "content-type": "application/json" },
  body: JSON.stringify({
    email: requiredEnv("DIRECTUS_ADMIN_EMAIL"),
    password: requiredEnv("DIRECTUS_ADMIN_PASSWORD"),
  }),
});
assert.equal(login.status, 200);
const directusAuth = { authorization: "Bearer " + (await login.json()).data.access_token };

async function json(url, options, status = 200) {
  const response = await fetch(url, options);
  const body = await response.text();
  assert.equal(response.status, status, body);
  return JSON.parse(body);
}

await json(base + "/api/integration/bundles", {}, 401);
await json(base + "/api/integration/bundles?page=0", { headers: auth }, 400);
const list = await json(base + "/api/integration/bundles", { headers: auth });
assert.equal(list.pageSize, 20);
assert.equal(list.hasNext, false);
const wedding = list.items.find((item) => item.code === "wedding_50_150_dj_basic");
const backline = list.items.find((item) => item.code === "backline_basic");
assert.ok(wedding && backline);
const bundle = await json(base + "/api/integration/bundles/" + backline.id, { headers: auth });
assert.equal(bundle.items.length, 3);

const pageUrl = base + "/api/integration/page-leads";
const contact = {
  requestId: randomUUID(),
  formVariant: "short",
  customerName: "Local contact",
  phone: "+79990000001",
  consent: true,
  pageId: "6",
  pageUrl: "https://example.com/stage",
};

function sendPage(input) {
  return fetch(pageUrl, {
    method: "POST",
    headers: { ...auth, "content-type": "application/json" },
    body: JSON.stringify(input),
  });
}

await json(pageUrl, { method: "POST" }, 401);
await json(pageUrl, { method: "POST", headers: { authorization: "Bearer invalid" } }, 401);
await json(pageUrl, { method: "POST", headers: auth, body: "{" }, 400);
assert.equal((await sendPage({ ...contact, consent: false })).status, 400);
assert.equal((await sendPage({ ...contact, description: "x".repeat(524288) })).status, 413);

async function checkPage(input, status) {
  const responses = await Promise.all([sendPage(input), sendPage(input)]);
  assert.deepEqual(responses.map((response) => response.status).sort(), [200, 201]);
  for (const response of responses) {
    assert.deepEqual(await response.json(), { leadId: input.requestId });
  }
  assert.equal((await sendPage({ ...input, customerName: "Changed on retry" })).status, 200);
  const options = { headers: directusAuth };
  const { data: record } = await json(
    directus + "/items/website_estimate_requests/" + input.requestId,
    options,
  );
  assert.deepEqual(record.payload, input);
  assert.equal(record.status, "new");
  assert.equal(record.bundle_status, status);
  const events = await json(
    directus + "/items/website_lead_events?filter[lead_id][_eq]=" + input.requestId,
    options,
  );
  assert.equal(events.data.length, 1);
  const estimates = await json(
    directus + "/items/estimates?filter[website_request_id][_eq]=" + input.requestId,
    options,
  );
  assert.equal(estimates.data.length, 0);
  return record;
}

await checkPage(contact, "none");
assert.equal((await sendPage({ ...contact, formVariant: "extended" })).status, 409);
await checkPage({ ...contact, requestId: randomUUID(), bundleId: randomUUID() }, "unavailable");
const extended = {
  ...contact,
  formVariant: "extended",
  requestId: randomUUID(),
  description: "Концерт",
  equipment: ["Пульт", "Микрофон"],
  guests: 80,
};
await checkPage(extended, "none");
const saved = await checkPage(
  { ...extended, requestId: randomUUID(), bundleId: bundle.id },
  "captured",
);
assert.deepEqual(saved.bundle_snapshot.items, bundle.items);
assert.equal(saved.bundle_snapshot.version, bundle.version);

const lead = {
  requestId: randomUUID(),
  bundleId: bundle.id,
  customerName: "Local integration test",
  phone: "+70000000000",
  eventDate: "2027-01-10",
  durationDays: 2,
  description: "Test concert",
  venue: "Test venue",
  comment: "Soundcheck at noon",
  performer: "Test band",
  rider: "https://example.com/rider.pdf",
  proposal: {
    id: "local-proposal",
    version: "published-1",
    title: "Test backline",
    url: "https://example.com/backline",
    priceFromRub: 14000,
    reviewRider: true,
  },
  items: bundle.items.map((item, index) => (index === 0 ? { ...item, baseQuantity: 2 } : item)),
};

function submit(payload, expected = 200) {
  return json(
    base + "/api/integration/leads",
    {
      method: "POST",
      headers: { ...auth, "content-type": "application/json" },
      body: JSON.stringify(payload),
    },
    expected,
  );
}
await submit({ ...lead, requestId: "invalid" }, 400);
const [created, concurrent] = await Promise.all([submit(lead), submit(lead)]);
assert.deepEqual(concurrent, created);
assert.deepEqual(await submit({ ...lead, customerName: "Changed on retry" }), created);

const { data: estimate } = await json(directus + "/items/estimates/" + created.estimateId, {
  headers: directusAuth,
});
assert.equal(estimate.status, "draft");
assert.equal(estimate.customer_name, lead.customerName);
assert.equal(estimate.parsed_request.rider, lead.rider);
assert.equal(estimate.parsed_request.website.version, lead.proposal.version);
assert.equal(estimate.parsed_request.bundleItems, undefined);

const { data: rows } = await json(
  directus + "/items/estimate_items?filter[estimate_id][_eq]=" + created.estimateId,
  { headers: directusAuth },
);
assert.equal(rows.length, 3);
assert.equal(Number(rows.find((row) => row.role_code === "drums").quantity), 2);
assert.ok(rows.some((row) => row.warnings.length > 0));
const subtotal = rows.reduce((sum, row) => sum + Number(row.line_total_rub), 0);
assert.equal(Number(estimate.total_rub), subtotal);

const page = await fetch(base + created.estimatePath);
assert.equal(page.status, 200);
assert.match(await page.text(), /Soundcheck at noon/);
const pdf = await fetch(base + "/api/estimates/" + created.estimateId + "/export/pdf");
assert.equal(pdf.status, 200);
assert.equal(
  Buffer.from(await pdf.arrayBuffer())
    .subarray(0, 4)
    .toString(),
  "%PDF",
);

const weddingPage = await fetch(base + "/bundles/" + wedding.id);
assert.equal(weddingPage.status, 200);
assert.match(await weddingPage.text(), /Создать смету из комплекта/);
console.log("Make Smeta API/DB/PDF smoke passed", {
  bundleId: wedding.id,
  estimatePath: created.estimatePath,
  subtotal,
});

if (process.env.FIRST_STAGE_SMOKE === "1") {
  const { checkForms } = await import("./first-stage-smoke.mjs");
  await checkForms({
    base,
    directus,
    directusAuth,
    json,
    requiredEnv,
    cms: localUrl("PAYLOAD_URL"),
    site: localUrl("SITE_URL"),
  });
}
