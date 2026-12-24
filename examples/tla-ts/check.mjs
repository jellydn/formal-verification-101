// Run every model and compare its exit code with the expected one.
// TLA-ts exits 0 when all invariants hold and 12 on an invariant violation.
// Other codes (for example 255 on a syntax error) are always a failure, so a
// broken model cannot pass as an "expected violation".
import { spawnSync } from "node:child_process";
import { readdirSync, rmSync } from "node:fs";

const PASS = 0;
const VIOLATION = 12;

const expected = {
	"lost-update.tla.ts": VIOLATION,
	"atomic-update.tla.ts": PASS,
	"atomic-update-probe.tla.ts": VIOLATION,
};

let ok = true;
for (const [file, want] of Object.entries(expected)) {
	const run = spawnSync("npx", ["tla", `models/${file}`], { encoding: "utf8" });
	const match = run.status === want;
	ok &&= match;
	console.log(
		`${match ? "ok  " : "FAIL"} ${file}: expected exit ${want}, got ${run.status}`,
	);
	if (!match) console.log(run.stdout.slice(-2000), run.stderr.slice(-2000));
}

for (const file of readdirSync("models")) {
	if (file.startsWith("Program_TTrace_")) rmSync(`models/${file}`);
	else if (file.endsWith(".tla.ts") && !(file in expected)) {
		console.log(`FAIL ${file}: add it to the expected map in check.mjs`);
		ok = false;
	}
}
process.exit(ok ? 0 : 1);
