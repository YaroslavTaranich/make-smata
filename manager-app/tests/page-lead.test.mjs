import assert from "node:assert/strict";
import test from "node:test";
import { pageLeadSchema } from "../src/lib/page-lead.ts";

const contact = {
  requestId: "c1b956e4-5690-4c8f-a41a-54ed78ef7006",
  formVariant: "short",
  pageId: "6",
  pageUrl: "https://4stage.example/zvuk/svadba",
  customerName: "Тестовый клиент",
  phone: "+79990000001",
  consent: true,
};

test("both variants accept a contact without inventing event details", () => {
  for (const formVariant of ["short", "extended"]) {
    const input = { ...contact, formVariant };
    assert.deepEqual(pageLeadSchema.parse(input), input);
  }
});

test("reject invalid contacts, page context and event fields", () => {
  for (const invalid of [
    { consent: false },
    { phone: "123" },
    { customerName: " " },
    { pageUrl: "javascript:alert(1)" },
    { pageId: 6 },
    { formVariant: "proposal" },
    { bundleId: "invalid" },
    { eventDate: "2026-02-29" },
    { durationDays: 1.5 },
    { guests: -1 },
    { equipment: "DJ" },
    { email: "invalid" },
  ]) {
    assert.equal(pageLeadSchema.safeParse({ ...contact, ...invalid }).success, false);
  }
});
