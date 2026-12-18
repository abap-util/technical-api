#!/usr/bin/env node
// Pins open-abap-core, the runtime library the transpiled unit tests run on.
// abap_transpile.json names it by URL, and the transpiler would clone its
// floating HEAD on every run, so the same commit could test green today and
// red tomorrow because open-abap-core moved. The transpiler reads a local
// folder before it falls back to the URL, so this script puts open-abap-core
// at the pinned commit into node/deps/open-abap-core (ignored by git).
// `npm run auto_transpile` calls it first.
//
//   node node/setup/fetch-deps.mjs                 fetch the pin (a no-op when it is there)
//   node node/setup/fetch-deps.mjs --print-latest  show open-abap-core's HEAD (to bump)
//
// To bump: run --print-latest, replace the sha below, then `npm test` - the
// bump is an ordinary reviewed commit.
//
// Why this commit: open-abap-core#1406 (91d84c6, 2026-12-17) added
// CL_SEC_SXML_WRITER=>ENCRYPT as a stub that dumps (ASSERT 1 = 'todo'). Before
// it the method did not exist, the dynamic call in crypt_aes_encrypt raised a
// catchable exception and ltcl_token_crypt->aes_cbc_round_trip returned early
// ("a runtime without CL_SEC_SXML_WRITER=>ENCRYPT"); a dump is not
// catchable. Move the pin past 91d84c6 once open-abap-core implements ENCRYPT.
import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.join(path.dirname(fileURLToPath(import.meta.url)), "..", "..");
const PIN = {
  name: "open-abap-core",
  url: "https://github.com/open-abap/open-abap-core",
  sha: "1a2e3379d87d1239e67477517eed00008d70e04b",
};
const dir = path.join(ROOT, "node", "deps", PIN.name);
const git = (...args) => execFileSync("git", args, { cwd: dir, stdio: ["ignore", "pipe", "inherit"] }).toString().trim();

if (process.argv.includes("--print-latest")) {
  const head = execFileSync("git", ["ls-remote", PIN.url, "HEAD"]).toString().split(/\s/)[0];
  console.log(`${PIN.name}: pinned ${PIN.sha}, HEAD ${head}`);
  process.exit(0);
}

if (fs.existsSync(path.join(dir, ".git"))) {
  let at = "";
  try {
    at = git("rev-parse", "HEAD");
  } catch {
    // a broken checkout - fetched again below
  }
  if (at === PIN.sha) {
    git("reset", "--quiet", "--hard");
    git("clean", "--quiet", "-fdx");
    process.exit(0);
  }
} else {
  fs.mkdirSync(dir, { recursive: true });
  git("init", "--quiet");
  git("remote", "add", "origin", PIN.url);
}
git("fetch", "--quiet", "--depth", "1", "origin", PIN.sha);
git("checkout", "--quiet", "--force", "FETCH_HEAD");
git("clean", "--quiet", "-fdx");
console.log(`fetch-deps: ${PIN.name} at ${PIN.sha}`);
