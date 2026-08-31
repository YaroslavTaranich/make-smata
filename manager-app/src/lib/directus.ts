import "server-only";

import fs from "node:fs";
import path from "node:path";

type DirectusEnvelope<T> = { data: T; meta?: { total_count?: number; filter_count?: number } };

let cachedToken: { value: string; expiresAt: number } | null = null;

function localDirectusEnv() {
  const envPath = path.resolve(process.cwd(), "../directus/.env");
  if (!fs.existsSync(envPath)) return {} as Record<string, string>;
  return Object.fromEntries(
    fs
      .readFileSync(envPath, "utf8")
      .split(/\r?\n/)
      .filter((line) => line && !line.startsWith("#") && line.includes("="))
      .map((line) => {
        const separator = line.indexOf("=");
        return [line.slice(0, separator), line.slice(separator + 1)];
      }),
  );
}

function config() {
  const fallback = localDirectusEnv();
  return {
    url: process.env.DIRECTUS_URL ?? "http://localhost:8055",
    email: process.env.DIRECTUS_ADMIN_EMAIL ?? fallback.DIRECTUS_ADMIN_EMAIL,
    password: process.env.DIRECTUS_ADMIN_PASSWORD ?? fallback.DIRECTUS_ADMIN_PASSWORD,
  };
}

async function accessToken() {
  if (cachedToken && cachedToken.expiresAt > Date.now() + 30_000) return cachedToken.value;
  const { url, email, password } = config();
  if (!email || !password) throw new Error("Directus credentials are not configured");
  const response = await fetch(`${url}/auth/login`, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ email, password }),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`Directus login failed: ${response.status}`);
  const payload = (await response.json()) as DirectusEnvelope<{
    access_token: string;
    expires: number;
  }>;
  cachedToken = { value: payload.data.access_token, expiresAt: Date.now() + payload.data.expires };
  return cachedToken.value;
}

export async function directus<T>(endpoint: string, init: RequestInit = {}) {
  const { url } = config();
  const token = await accessToken();
  const response = await fetch(`${url}${endpoint}`, {
    ...init,
    headers: {
      authorization: `Bearer ${token}`,
      "content-type": "application/json",
      ...init.headers,
    },
    cache: "no-store",
  });
  if (!response.ok)
    throw new Error(`Directus ${endpoint}: ${response.status} ${await response.text()}`);
  if (response.status === 204) return { data: null as T };
  return (await response.json()) as DirectusEnvelope<T>;
}

export async function collectionCount(collection: string, filter = "") {
  const suffix = filter ? `&${filter}` : "";
  const payload = await directus<Array<{ count: string }>>(
    `/items/${collection}?aggregate[count]=*${suffix}`,
  );
  return Number(payload.data[0]?.count ?? 0);
}
