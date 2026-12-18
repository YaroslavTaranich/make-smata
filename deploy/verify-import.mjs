// Compare every imported column from the two trusted local pg_dump snapshots.
// Extra columns from newer migrations and newly seeded backline rows are allowed.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const id = process.argv[2];
assert.match(id, /^d123-[a-f0-9]{10}$/);
for (const [file, service, role] of [
  ["catalog", "manager-postgres", "smeta"],
  ["content", "site-db", "payload"],
]) {
  const dump = readFileSync(new URL(`../.local/content-export/${file}.sql`, import.meta.url), "utf8");
  const tables = [...dump.matchAll(/^COPY public\.(\w+) \(([\w, "]+)\) FROM stdin;\n([\s\S]*?)^\\\.$/gm)];
  assert(tables.length > 0);
  let total = 0;
  for (const [, table, columns, body] of tables) {
    const query = `COPY (SELECT ${columns} FROM public."${table}") TO STDOUT`;
    const rows = execFileSync("docker", [
      "exec", "-e", "PGTZ=UTC", `${id}-${service}-1`, "psql", "-Xq", "-U", role,
      "-d", role, "-v", "ON_ERROR_STOP=1", "-c", query,
    ], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
    const expected = body.split("\n").filter(Boolean);
    const actual = new Set(rows.split("\n").filter(Boolean));
    for (const row of expected) assert(actual.delete(row), `Missing or changed row in ${table}`);
    if (!["bundle_templates", "bundle_template_items"].includes(table)) {
      assert.equal(actual.size, 0, `Unexpected rows in ${table}`);
    }
    total += expected.length;
  }
  console.log(file, tables.length, "tables,", total, "source rows matched");
}
