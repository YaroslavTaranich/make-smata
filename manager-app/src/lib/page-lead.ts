import { z } from "zod";

const text = z.string().trim().min(1).max(500);
const details = z.string().trim().max(10000);

export const pageLeadSchema = z.strictObject({
  requestId: z.uuid().toLowerCase(),
  formVariant: z.enum(["short", "extended"]),
  pageId: text,
  pageUrl: z.url({ protocol: /^https?$/ }).max(2048),
  customerName: text,
  phone: z
    .string()
    .trim()
    .regex(/^\+[1-9]\d{6,14}$/),
  consent: z.literal(true),
  bundleId: z.uuid().optional(),
  email: z.email().max(254).optional(),
  description: details.optional(),
  eventDate: z.iso.date().optional(),
  eventType: text.optional(),
  venue: text.optional(),
  guests: z.number().int().min(0).max(1000000).optional(),
  durationDays: z.number().int().min(1).max(365).optional(),
  equipment: z.array(text).max(200).optional(),
  comment: details.optional(),
  performer: text.optional(),
  rider: details.optional(),
});
