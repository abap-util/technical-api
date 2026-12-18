#!/usr/bin/env node
/*
 * mirror-check.mjs - compares a consumer's copy of ajson and S-RTTI
 * (src/00/01, src/00/02 here) with this checkout. It is the half of
 * consumers.yaml that sync-check.mjs does not cover: sync-check reads the
 * consumer's .github/abap-util.json, ajson and S-RTTI are listed in its
 * .github/vendor-mirror.json instead.
 *
 *   node .github/scripts/mirror-check.mjs --consumer <dir>
 *
 * The manifest, in the consumer (its own vendor-mirror.mjs writes the copy
 * from it - the same file in every consumer):
 *
 *   segment    every name is z..._(cl|if|cx)_<segment>_...
 *   tests      false: the copy carries no unit tests - the test classes are
 *              left out, and the XML no longer declares them
 *   mirrors    [{ repo, path, target, names: { zabaputil_name: own_name }, dropped }]
 *
 * Only the entries whose repo is abap-util/technical-api (or its former name
 * abap-util/abap-util) are compared. This
 * script rebuilds what the consumer's vendor-mirror.mjs would write from this
 * checkout - the same rename, the same handling of tests - and runs none of
 * the consumer's code.
 *
 * Findings (exit 1):
 *   - an object here that the manifest neither names nor drops (a new one)
 *   - an object the manifest lists that is not here any more
 *   - a file of the copy that differs, is missing, or is not here
 * A consumer that fails: run its vendor-mirror.mjs (bump-deps or a dispatch
 * of its vendor-mirror.yaml) and commit the result.
 */
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "../..");
const REPO = "abap-util/technical-api";
// the name this repository had before it was renamed: GitHub redirects it,
// and manifests written before the rename still name it (mcp-app-endpoint)
const NAMES = [REPO, "abap-util/abap-util"];
const args = process.argv.slice(2);
const consumer = args.includes("--consumer") ? args[args.indexOf("--consumer") + 1] : undefined;
if (!consumer) {
  console.error("usage: mirror-check.mjs --consumer <dir>");
  process.exit(2);
}
const consumerDir = resolve(consumer);
const manifestFile = join(consumerDir, ".github/vendor-mirror.json");
if (!existsSync(manifestFile)) {
  console.error(`mirror-check: no manifest at ${manifestFile}`);
  process.exit(2);
}
const { tests = true, mirrors = [] } = JSON.parse(readFileSync(manifestFile, "utf8"));
const ours = mirrors.filter((m) => NAMES.includes(String(m.repo).toLowerCase()));
if (ours.length === 0) {
  console.log(`mirror-check: ${manifestFile} takes nothing from ${REPO}`);
  process.exit(0);
}

// every name of every mirror, longest first - as the consumer's script does
const table = Object.fromEntries(ours.flatMap((m) => Object.entries(m.names)));
const pattern = new RegExp(
  `\\b(${Object.keys(table).sort((a, b) => b.length - a.length).join("|")})\\b`,
  "gi",
);
const rename = (text) =>
  text.replace(pattern, (hit) => {
    const to = table[hit.toLowerCase()];
    return hit === hit.toUpperCase() ? to.toUpperCase() : to;
  });
const objectOf = (file) => file.split(".")[0].toLowerCase();

const findings = [];
for (const mirror of ours) {
  const src = join(ROOT, mirror.path ?? "src");
  if (!existsSync(src)) {
    findings.push(`${mirror.path}: not in ${REPO}`);
    continue;
  }
  const dropped = mirror.dropped ?? [];
  let files = readdirSync(src).filter((f) => f.toLowerCase().startsWith("zabaputil_"));
  if (!tests) files = files.filter((f) => !f.endsWith(".testclasses.abap"));
  const objects = new Set(files.map(objectOf));
  for (const o of objects) {
    if (!mirror.names[o] && !dropped.includes(o)) {
      findings.push(`${o} is new in ${mirror.path} - add it to names or dropped in .github/vendor-mirror.json`);
    }
  }
  for (const o of [...Object.keys(mirror.names), ...dropped]) {
    if (!objects.has(o)) findings.push(`${o} is listed in .github/vendor-mirror.json but not in ${mirror.path} any more`);
  }

  const expected = new Map();
  for (const f of files) {
    const o = objectOf(f);
    if (!mirror.names[o]) continue;
    let content = rename(readFileSync(join(src, f), "utf8"));
    if (!tests && f.endsWith(".xml")) {
      content = content.replace(/^[ \t]*<WITH_UNIT_TESTS>X<\/WITH_UNIT_TESTS>\r?\n/m, "");
    }
    expected.set(mirror.names[o] + f.slice(o.length), content);
  }
  const target = join(consumerDir, mirror.target);
  const present = existsSync(target) ? readdirSync(target).filter((f) => f.startsWith("z")) : [];
  for (const f of present) {
    if (!expected.has(f)) findings.push(`${mirror.target}/${f}: not in ${REPO}`);
  }
  for (const [f, content] of expected) {
    if (!present.includes(f)) findings.push(`${mirror.target}/${f}: missing`);
    else if (readFileSync(join(target, f), "utf8") !== content) findings.push(`${mirror.target}/${f}: differs`);
  }
}

if (findings.length) {
  for (const f of findings) console.error(`mirror-check: ${f}`);
  console.error(
    `mirror-check: ${findings.length} finding(s) - run the consumer's vendor-mirror.mjs and commit; the copy is never edited by hand`,
  );
  process.exit(1);
}
console.log(`mirror-check: ${ours.map((m) => m.target).join(", ")} match ${REPO}`);
