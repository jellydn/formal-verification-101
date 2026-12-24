// Run every model and compare the result with the expected result.
// TLA-ts exits 0 when all invariants hold and non-zero on a violation.
import { spawnSync } from "node:child_process";
import { readdirSync, rmSync } from "node:fs";

const expected = {
  "lost-update.tla.ts": "fail",
  "atomic-update.tla.ts": "pass",
  "atomic-update-probe.tla.ts": "fail",
};

let ok = true;
for (const [file, want] of Object.entries(expected)) {
  const run = spawnSync("npx", ["tla", `models/${file}`], { encoding: "utf8" });
  const got = run.status === 0 ? "pass" : "fail";
  const mark = got === want ? "ok  " : "FAIL";
  if (got !== want) ok = false;
  console.log(`${mark} ${file}: expected ${want}, got ${got} (exit ${run.status})`);
  if (got !== want) console.log(run.stdout.slice(-2000));
}

const known = new Set(Object.keys(expected));
for (const file of readdirSync("models")) {
  if (file.startsWith("Program_TTrace_")) rmSync(`models/${file}`);
  else if (file.endsWith(".tla.ts") && !known.has(file)) {
    console.log(`FAIL ${file}: add it to the expected map in check.mjs`);
    ok = false;
  }
}
process.exit(ok ? 0 : 1);
