#!/usr/bin/env node
/*
 * extract.mjs - takes methods out of a class of this catalog together with
 * everything they need: the private helpers they call (transitively), the
 * types, constants and class data they name, and the class constructor. That
 * is the closure a trimmed copy has to carry - worked out here instead of by
 * hand.
 *
 *   node .github/scripts/extract.mjs <method> [<method> ...] [options]
 *
 *   (no option)            print a class that carries exactly these methods
 *   --list                 print the names of the closure, nothing else
 *   --add-to <copy>        print what the copy lacks of it: the declarations per
 *                          section and the implementations, ready to paste
 *   --add-to <copy> --write   put them into the copy: declarations at the end of
 *                          their section, implementations at the end of the class
 *   --out <file>           write the output there instead of printing it
 *   --class <file>         the master class (default: the context class)
 *   --prefix <p> --segment <s>   rename `zabaputil_<type>_util_` to `<p>_<type>_<s>_`
 *                          (abap2UI5: --prefix z2ui5 --segment ui5). With --add-to
 *                          the rename is read from the class name of the copy.
 *
 * What counts as needed: a name of the class - a method, a type, a constant,
 * class data - that stands in the declaration or the body of something
 * needed, comments left out. A literal that spells the name of a method
 * counts as a call of it (a dynamic call). That can keep a name too many,
 * never one too few.
 */
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const argv = process.argv.slice(2);
const flags = new Set(['--list', '--write']);
const valued = new Set(['--add-to', '--out', '--class', '--prefix', '--segment']);
const opt = {}; const wanted = [];
for (let i = 0; i < argv.length; i++) {
  if (flags.has(argv[i])) opt[argv[i]] = true;
  else if (valued.has(argv[i])) opt[argv[i]] = argv[++i];
  else if (argv[i].startsWith('--')) { console.error(`unknown option ${argv[i]}`); process.exit(2); } else wanted.push(argv[i].toLowerCase());
}
if (!wanted.length) {
  console.error('usage: extract.mjs <method> [<method> ...] [--list] [--add-to <copy> [--write]] [--out <file>] [--class <file>] [--prefix <p> --segment <s>]');
  process.exit(2);
}

// a line as code: comments cut off, the characters of a literal blanked;
// lits collects what the literals of the line say. mode is carried from line
// to line: the { } of a string template may span lines, a literal may not.
function codeOf(line, lits, mode) {
  if (line.startsWith('*') && !mode.length) return '';
  let out = ''; let lit = '';
  for (let i = 0; i < line.length; i++) {
    const ch = line[i]; const m = mode[mode.length - 1];
    if (m === "'" || m === '`') {
      if (ch !== m) { out += ' '; lit += ch; } else if (line[i + 1] === m) { out += '  '; lit += ch; i++; } else { out += ch; mode.pop(); lits.push(lit); lit = ''; }
      continue;
    }
    if (m === '|') {
      if (ch === '\\' && i + 1 < line.length) { out += '  '; i++; } else if (ch === '|') { out += ch; mode.pop(); } else if (ch === '{') { out += ch; mode.push('{'); } else out += ' ';
      continue;
    }
    if (ch === '"') break;
    if (ch === "'" || ch === '`' || ch === '|') { out += ch; mode.push(ch); continue; }
    if (m === '{' && ch === '}') { out += ch; mode.pop(); continue; }
    out += ch;
  }
  while (mode.length && mode[mode.length - 1] !== '{') mode.pop();
  return out;
}

// a class file as blocks: every declaration of the definition and every method
// of the implementation with the comment lines that belong to it
//   { from, to, part: 'def' | 'impl', section, kind, names: [...], code, lits, fixed }
// fixed blocks are kept whatever is asked for: the class statements, the
// sections, interfaces, aliases, a comment that stands on its own.
function parse(text) {
  const lines = text.split('\n');
  const blocks = []; let part = null; let section = null;
  let stmt = ''; let stmtFrom = -1; let gapFrom = 0; let group = null;
  const lits = []; const mode = [];
  const push = (from, to, more) => blocks.push({ from, to, part, section, names: [], code: '', lits: [], fixed: false, ...more });
  // the lines between two statements: what follows the last blank line belongs
  // to the statement that comes, the rest stands on its own
  const head = (from, to) => {
    let cut = from;
    for (let i = from; i < to; i++) if (!lines[i].trim()) cut = i + 1;
    return cut;
  };
  const names = (kind, body) => {
    const out = []; let depth = 0;
    for (const p of body.split(/,\s+/)) {
      const t = p.trim(); let m;
      if ((m = /^BEGIN OF (?:ENUM )?(\S+)/i.exec(t))) { if (depth++ === 0) out.push(m[1]); continue; }
      if (/^END OF /i.test(t)) { depth--; continue; }
      if (depth === 0 && (m = /^([A-Za-z0-9_]+)/.exec(t))) out.push(m[1]);
    }
    return out.map((n) => n.toLowerCase());
  };
  let method = null;
  for (let i = 0; i < lines.length; i++) {
    const code = codeOf(lines[i], lits, mode);
    if (!code.trim() && !stmt) continue;
    if (!stmt.trim()) stmtFrom = i;
    stmt += ` ${code}`;
    if (mode.length || !/\.\s*$/.test(code)) continue;
    const s = stmt.replace(/\s+/g, ' ').trim().replace(/\.$/, '').trim();
    const sLits = lits.splice(0); stmt = '';
    let m;
    if (part === 'impl' && method) {
      method.code += ` ${s}`; method.lits.push(...sLits);
      if (/^ENDMETHOD$/i.test(s)) { method.to = i; blocks.push(method); method = null; gapFrom = i + 1; }
      continue;
    }
    if ((m = /^CLASS (\S+) (DEFINITION|IMPLEMENTATION)/i.exec(s))) {
      if (/DEFERRED|LOAD/i.test(s)) { push(gapFrom, i, { part: part || 'def', fixed: true }); gapFrom = i + 1; continue; }
      part = /^DEFINITION$/i.test(m[2]) ? 'def' : 'impl'; section = null;
      push(gapFrom, i, { fixed: true, kind: 'class', names: [m[1].toLowerCase()] }); gapFrom = i + 1; continue;
    }
    if (/^ENDCLASS$/i.test(s)) { push(gapFrom, i, { fixed: true, kind: 'endclass' }); gapFrom = i + 1; part = null; continue; }
    if (part === 'impl') {
      if ((m = /^METHOD (\S+)/i.exec(s))) {
        const at = head(gapFrom, stmtFrom);
        // a comment between two methods goes with the method that follows it
        if (at > gapFrom) push(gapFrom, at - 1, { kind: 'comment', follows: true });
        method = { from: at, to: i, part, section: null, kind: 'method', names: [m[1].toLowerCase()], code: '', lits: [...sLits], fixed: false };
        continue;
      }
      push(gapFrom, i, { fixed: true }); gapFrom = i + 1; continue;
    }
    if (part !== 'def') { push(gapFrom, i, { part: 'def', fixed: true }); gapFrom = i + 1; continue; }
    if ((m = /^(PUBLIC|PROTECTED|PRIVATE) SECTION$/i.exec(s))) {
      section = m[1].toLowerCase(); push(gapFrom, i, { fixed: true, kind: 'section' }); gapFrom = i + 1; continue;
    }
    // BEGIN OF ... END OF written as statements of their own: one block
    if (group) {
      group.code += ` ${s}`;
      if (new RegExp(`END OF ${group.name}$`, 'i').test(s)) { group.to = i; delete group.name; blocks.push(group); group = null; gapFrom = i + 1; }
      continue;
    }
    const at = head(gapFrom, stmtFrom);
    // a comment on its own stays - right behind a section it is the header of the class
    if (at > gapFrom) push(gapFrom, at - 1, { fixed: blocks.length > 0 && blocks[blocks.length - 1].kind === 'section', kind: 'comment', follows: true });
    if ((m = /^(TYPES|CONSTANTS|CLASS-DATA|DATA):? (.*)$/i.exec(s))) {
      const kind = { types: 'type', constants: 'constant', 'class-data': 'data', data: 'data' }[m[1].toLowerCase()];
      const open = /^BEGIN OF (?:ENUM )?(\S+)$/i.exec(m[2].trim());
      if (open) { group = { from: at, to: i, part, section, kind, names: [open[1].toLowerCase()], code: s, lits: [], fixed: false, name: open[1] }; continue; }
      push(at, i, { kind, names: names(kind, m[2]), code: s, lits: sLits }); gapFrom = i + 1; continue;
    }
    if ((m = /^(CLASS-METHODS|METHODS):? (\S+)/i.exec(s))) {
      push(at, i, { kind: 'method', names: [m[2].toLowerCase()], code: s, lits: sLits }); gapFrom = i + 1; continue;
    }
    push(at, i, { fixed: true, kind: 'other', code: s }); gapFrom = i + 1;
  }
  if (gapFrom < lines.length) blocks.push({ from: gapFrom, to: lines.length - 1, part: null, section: null, names: [], code: '', lits: [], fixed: true });
  // a comment that stood in front of a declaration goes with what follows it
  for (let i = 0; i < blocks.length; i++) if (blocks[i].follows && !blocks[i].fixed) blocks[i].next = blocks[i + 1];
  return { lines, blocks };
}

const master = opt['--class'] ? resolve(opt['--class']) : join(root, 'src', 'zabaputil_cl_util_util_context.clas.abap');
const { lines, blocks } = parse(readFileSync(master, 'utf8').replace(/\r\n/g, '\n'));
const className = blocks.find((b) => b.kind === 'class').names[0];

// every name of the class and the blocks that declare or implement it
const byName = new Map();
for (const b of blocks) for (const n of b.names) if (!b.fixed) { if (!byName.has(n)) byName.set(n, []); byName.get(n).push(b); }
const isMethod = (n) => byName.get(n)?.some((b) => b.kind === 'method');

const unknown = wanted.filter((n) => !isMethod(n));
if (unknown.length) { console.error(`no such method in ${className}: ${unknown.join(', ')}`); process.exit(1); }

const need = new Set(); const todo = [...wanted];
if (isMethod('class_constructor')) todo.push('class_constructor');
while (todo.length) {
  const n = todo.pop();
  if (need.has(n)) continue;
  need.add(n);
  for (const b of byName.get(n)) {
    for (const t of b.code.toLowerCase().match(/[a-z_][a-z0-9_]*/g) || []) if (byName.has(t) && !need.has(t)) todo.push(t);
    for (const l of b.lits) { const t = l.trim().toLowerCase(); if (isMethod(t) && !need.has(t)) todo.push(t); }
  }
}
const kept = (b) => b.fixed || (b.follows ? kept(b.next) : b.names.some((n) => need.has(n)));

// the rename: zabaputil_<type>_util_ -> <prefix>_<type>_<segment>_
let prefix = opt['--prefix']; let segment = opt['--segment'];
let copy = null;
if (opt['--add-to']) {
  copy = { path: resolve(opt['--add-to']) };
  copy.text = readFileSync(copy.path, 'utf8').replace(/\r\n/g, '\n');
  Object.assign(copy, parse(copy.text));
  const name = copy.blocks.find((b) => b.kind === 'class')?.names[0] || '';
  const tail = className.replace(/^zabaputil_[a-z]+_util_/, '');
  const m = new RegExp(`^(.+)_cl_(.+)_${tail}$`).exec(name);
  if (!prefix && m) { prefix = m[1]; segment = m[2]; }
  if (!prefix) { console.error(`${name}: not a renamed ${className} - give --prefix and --segment`); process.exit(1); }
}
if ((prefix === undefined) !== (segment === undefined)) { console.error('--prefix and --segment go together'); process.exit(2); }
const rename = (s) => (prefix ? s.replace(/zabaputil_([a-z]+)_util_/gi, (all, type) => `${all === all.toUpperCase() ? `${prefix}_${type}_${segment}_`.toUpperCase() : `${prefix}_${type.toLowerCase()}_${segment}_`}`) : s);
const source = (list) => rename(list.map((b) => lines.slice(b.from, b.to + 1).join('\n')).join('\n'));
const tidy = (s) => `${s.replace(/\n{3,}/g, '\n\n').replace(/\s+$/, '')}\n`;

let output;
if (opt['--list']) {
  const out = [];
  for (const [title, test] of [['methods, public', (b) => b.kind === 'method' && b.part === 'def' && b.section === 'public'],
    ['methods, protected and private', (b) => b.kind === 'method' && b.part === 'def' && b.section !== 'public'],
    ['types', (b) => b.kind === 'type'], ['constants', (b) => b.kind === 'constant'], ['class data', (b) => b.kind === 'data']]) {
    const list = blocks.filter((b) => !b.fixed && test(b) && kept(b)).flatMap((b) => b.names.filter((n) => need.has(n) || b.kind !== 'method'));
    if (list.length) out.push(`${title} (${list.length}): ${list.join(' ')}`);
  }
  output = `${out.join('\n')}\n`;
} else if (copy) {
  // what the copy has, by name - its own layout and comments stay as they are
  const has = new Set(copy.blocks.filter((b) => !b.fixed).flatMap((b) => b.names));
  const lacks = (b) => !b.fixed && !b.follows && kept(b) && !b.names.some((n) => has.has(n));
  const withHead = (list) => list.flatMap((b) => { const i = blocks.indexOf(b); return blocks[i - 1]?.follows && blocks[i - 1].next === b ? [blocks[i - 1], b] : [b]; });
  const parts = ['public', 'protected', 'private'].map((sec) => ({ sec, list: withHead(blocks.filter((b) => b.part === 'def' && b.section === sec && lacks(b))) }));
  const impl = withHead(blocks.filter((b) => b.part === 'impl' && lacks(b)));
  // class data the copy gets has to be set where the copy sets its own: the
  // lines of the master's class constructor that assign it go into the copy's
  const ctorOf = (list) => list.find((b) => b.part === 'impl' && b.kind === 'method' && b.names[0] === 'class_constructor');
  const ctor = ctorOf(blocks); const copyCtor = ctorOf(copy.blocks);
  const fresh = new Set(parts.flatMap((p) => p.list).filter((b) => b.kind === 'data').flatMap((b) => b.names));
  const setters = ctor && copyCtor ? lines.slice(ctor.from, ctor.to + 1).filter((l) => { const m = /^\s*([a-z0-9_]+)\s*=/i.exec(l); return m && fresh.has(m[1].toLowerCase()); }) : [];
  const count = parts.reduce((a, p) => a + p.list.length, 0) + impl.length + setters.length;
  if (opt['--write']) {
    const cl = copy.lines.slice(); const ins = [];
    for (const p of parts) {
      if (!p.list.length) continue;
      // the end of the section: the line in front of the next section or of ENDCLASS
      const i = copy.blocks.findIndex((b) => b.kind === 'section' && b.section === p.sec);
      if (i < 0) { console.error(`the copy has no ${p.sec.toUpperCase()} SECTION for ${p.list.flatMap((b) => b.names).join(', ')}`); process.exit(1); }
      const end = copy.blocks.slice(i + 1).find((b) => b.kind === 'section' || b.kind === 'endclass');
      ins.push({ at: end.from, text: source(p.list) });
    }
    if (impl.length) {
      const ends = copy.blocks.filter((b) => b.kind === 'endclass');
      ins.push({ at: ends[ends.length - 1].from, text: source(impl) });
    }
    if (setters.length) ins.push({ at: copyCtor.to, text: rename(setters.join('\n')) });
    // end.from is the first line of the gap in front of the statement: put the
    // text there, behind what the copy has, and keep one blank line around it
    for (const x of ins.sort((a, b) => b.at - a.at)) {
      let at = x.at; while (at > 0 && !cl[at - 1].trim()) at--;
      cl.splice(at, 0, '', ...x.text.replace(/^\n+|\n+$/g, '').split('\n'));
    }
    if (count) writeFileSync(copy.path, tidy(cl.join('\n')));
    output = `${count ? `${copy.path}: added` : 'nothing to add:'} ${[...parts.flatMap((p) => p.list), ...impl.filter((b) => b.kind === 'method' && !blocks.some((d) => d.part === 'def' && d.names[0] === b.names[0] && lacks(d)))].flatMap((b) => b.names).join(' ') || 'the copy has all of it'}\n`;
  } else {
    const out = [];
    for (const p of parts) if (p.list.length) out.push(`* ---- ${p.sec.toUpperCase()} SECTION: add these declarations ----`, source(p.list), '');
    if (setters.length) out.push('* ---- METHOD class_constructor: add these lines ----', rename(setters.join('\n')), '');
    if (impl.length) out.push('* ---- IMPLEMENTATION: add these methods ----', source(impl), '');
    output = count ? tidy(out.join('\n')) : 'the copy has all of it\n';
  }
} else {
  output = tidy(source(blocks.filter(kept)));
}
if (opt['--out']) writeFileSync(resolve(opt['--out']), output); else process.stdout.write(output);
