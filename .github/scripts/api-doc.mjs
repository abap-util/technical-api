#!/usr/bin/env node
// Writes API.md: every public method of every class of this repository, with
// the first sentence of its ABAP Doc and its parameters. The document is
// generated - change the ABAP Doc in the class, then run `npm run api`.
//
//   node .github/scripts/api-doc.mjs           write API.md
//   node .github/scripts/api-doc.mjs --check   fail if API.md is not current
//   node .github/scripts/api-doc.mjs --html <dir>  write <dir>/index.html, the same content as a page,
//                                                  <dir>/api.json, the same as data, <dir>/api-full.md,
//                                                  every method with its whole ABAP Doc and a call from
//                                                  the unit tests, <dir>/api/<class>[-<topic>].md, the
//                                                  same in one file per topic, and <dir>/llms.txt, the
//                                                  index of all of it for a language model
//   node .github/scripts/api-doc.mjs --missing     list public methods without ABAP Doc
//
// .github/api-doc.json: title and intro, the folders left out, the groups of
// the class table (by folder), a text per class that has no ABAP Doc of its
// own, the parameters every method has (named once, not per row), for a
// class with many methods the topics its methods are sorted into by prefix,
// the marks: what a row says behind its text when the ABAP Doc of the
// method says it anywhere - { label, match (a regular expression), note } -,
// the address of the page and the rules llms.txt hands to a model.
import { readFileSync, writeFileSync, readdirSync, statSync, existsSync, mkdirSync } from 'node:fs';
import { join, relative, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
const cfg = JSON.parse(readFileSync(join(root, '.github', 'api-doc.json'), 'utf8'));

function walk(dir) {
  const out = [];
  for (const name of readdirSync(dir).sort()) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) out.push(...walk(p));
    else if (/\.(clas|intf)\.abap$/.test(name)) out.push(p);
  }
  return out;
}

const esc = (s) => s.replace(/\|/g, '\\|').replace(/</g, '&lt;').replace(/>/g, '&gt;');

// the text of a "! block up to the first @parameter / @raising
function docText(lines) {
  const text = [];
  for (const l of lines) {
    if (/^@/.test(l)) break;
    text.push(l);
  }
  return text.join(' ').replace(/<\/?[a-z]+[^>]*>/gi, '').replace(/\s+/g, ' ').trim();
}

// the texts of the @parameter lines of a "! block: { name: text }
function docParams(lines) {
  const out = {}; let cur = null;
  for (const l of lines) {
    const m = /^@parameter\s+(\S+)\s*\|\s*(.*)$/i.exec(l);
    if (m) { cur = m[1].toLowerCase(); out[cur] = m[2]; continue; }
    if (/^@/.test(l)) { cur = null; continue; }
    if (cur) out[cur] += ` ${l}`;
  }
  for (const k of Object.keys(out)) out[k] = out[k].replace(/<\/?[a-z]+[^>]*>/gi, '').replace(/\s+/g, ' ').trim();
  return out;
}

// what the ABAP Doc of a method says anywhere and its row has to say too
const marks = (cfg.marks || []).map((m) => ({ ...m, re: new RegExp(m.match, 'i') }));

// what a row says: the first sentence, and of a long one the part in front of
// its first colon, semicolon or dash - the rest is in the class
function brief(text) {
  const t = text.split(/(?<!\b(?:e\.g|i\.e|etc|incl|resp|vs))\.\s+/)[0].replace(/\.$/, '');
  if (t.length <= 150) return t;
  const depth = (i) => (t.slice(0, i).match(/\(/g) || []).length - (t.slice(0, i).match(/\)/g) || []).length;
  const cut = [...t.matchAll(/: | - |; /g)].map((m) => m.index).filter((i) => i >= 40 && i <= 150 && depth(i) === 0);
  if (cut.length) return t.slice(0, cut[cut.length - 1]);
  return `${t.slice(0, t.lastIndexOf(' ', 150))} ...`;
}

// the statements of the public section: [{ doc: [...], text }] - comments and
// pragmas taken out, literals kept, the "! lines in front of a statement kept
function statements(path) {
  const src = readFileSync(path, 'utf8').split(/\r?\n/);
  const out = []; let doc = []; let cur = ''; let lit = null; let inPublic = false; let header = null;
  let start = 0; let no = 0;
  // where each method is implemented: the line of its METHOD statement
  const impl = new Map();
  src.forEach((l, i) => { const m = /^\s*METHOD\s+([A-Za-z0-9_]+)(?:\s+##\S+)*\s*\./i.exec(l); if (m && !impl.has(m[1].toLowerCase())) impl.set(m[1].toLowerCase(), i + 1); });
  const flush = () => {
    const text = cur.replace(/\s+/g, ' ').trim(); cur = '';
    if (!text) return;
    if (/^(CLASS|INTERFACE)\s/i.test(text) && !header) { header = { doc, text }; doc = []; if (/^INTERFACE/i.test(text)) inPublic = true; return; }
    if (/^PUBLIC SECTION$/i.test(text)) { inPublic = true; doc = []; return; }
    if (/^(PROTECTED|PRIVATE) SECTION$/i.test(text) || /^END(CLASS|INTERFACE)$/i.test(text)) { inPublic = false; doc = []; return 'end'; }
    if (inPublic) out.push({ doc, text, line: start });
    doc = [];
  };
  for (const line of src) {
    no++;
    const t = line.trim();
    if (!lit && !cur.trim() && t.startsWith('"!')) { doc.push(t.slice(2).trim()); continue; }
    if (!lit && (line.startsWith('*') || t.startsWith('"'))) { if (!cur.trim() && !t.startsWith('"!')) doc = []; continue; }
    for (let i = 0; i < line.length; i++) {
      const ch = line[i];
      if (!cur.trim() && /\S/.test(ch)) start = no;
      if (lit) { cur += ch; if (ch === lit) lit = null; continue; }
      if (ch === "'" || ch === '`' || ch === '|') { lit = ch; cur += ch; continue; }
      if (ch === '"') break;
      if (ch === '.' && (i + 1 === line.length || /\s/.test(line[i + 1]))) { if (flush() === 'end') return { header, list: out, impl }; continue; }
      cur += ch;
    }
    cur += ' ';
  }
  return { header, list: out, impl };
}

const SECTIONS = ['IMPORTING', 'EXPORTING', 'CHANGING', 'RETURNING', 'RAISING'];

// the words of a statement, a literal ('..', `..`, |..|) as one word
function words(text) {
  return text.match(/'(?:[^']|'')*'|`(?:[^`]|``)*`|\|[^|]*\||\S+/g) || [];
}

function parseParams(decl) {
  const groups = { IMPORTING: [], EXPORTING: [], CHANGING: [], RETURNING: [], RAISING: [] };
  const tok = words(decl).filter((t) => !/^##/.test(t));
  const isType = (t) => /^(TYPE|LIKE)$/i.test(t || '');
  let cur = null; let p = null; let part = null;
  for (let i = 0; i < tok.length; i++) {
    const u = tok[i].toUpperCase();
    if (SECTIONS.includes(u)) { cur = u; p = null; continue; }
    if (!cur) continue;
    if (cur === 'RAISING') { groups.RAISING.push(tok[i].toLowerCase()); continue; }
    // a parameter is the word in front of TYPE or LIKE
    // (`type TYPE clike` is a parameter called type: the word in front of it is not one)
    if (isType(tok[i + 1]) && !isType(tok[i + 2]) && !(part === 'type' && p && p.type.length === 0)) {
      let name = tok[i].replace(/^!/, '');
      const m = /^(?:VALUE|REFERENCE)\((.*)\)$/i.exec(name);
      if (m) name = m[1];
      p = { name: name.toLowerCase(), optional: false, type: [], def: null }; part = null;
      groups[cur].push(p);
      continue;
    }
    if (!p) continue;
    if (isType(tok[i])) { part = 'type'; if (u === 'LIKE') p.type.push('LIKE'); continue; }
    if (u === 'OPTIONAL') { p.optional = true; part = null; continue; }
    if (u === 'DEFAULT' && part !== 'def' && !/^(WITH)$/i.test(tok[i - 1])) { p.optional = true; part = 'def'; continue; }
    if (part === 'type') p.type.push(tok[i]);
    else if (part === 'def' && p.def === null) p.def = tok[i];
  }
  const tidy = (t) => t.map((x) => (/^[A-Z-]+$/.test(x) ? x : x.toLowerCase())).join(' ');
  for (const g of SECTIONS.slice(0, 4)) for (const q of groups[g]) q.type = tidy(q.type);
  return groups;
}

// TYPES statements -> [{ name, def }]; a structure lists its components
function parseTypes(text) {
  const out = []; let struct = null;
  const body = text.replace(/^TYPES:?\s*/i, '');
  for (const part of body.split(/,\s+/)) {
    const t = part.trim(); let m;
    if ((m = /^BEGIN OF (\S+)/i.exec(t))) { if (!struct) struct = { name: m[1].toLowerCase(), comps: [], depth: 0 }; else struct.depth++; continue; }
    if (/^END OF /i.test(t)) { if (struct && struct.depth === 0) { out.push({ name: struct.name, comps: struct.comps }); struct = null; } else if (struct) struct.depth--; continue; }
    if (!(m = /^(\S+)\s+(TYPE|LIKE)\s+(.*)$/i.exec(t))) { if (struct && /^INCLUDE /i.test(t)) struct.comps.push({ name: '...', type: t.toLowerCase() }); continue; }
    const type = m[3].replace(/\s+##\S+/g, '').split(' ').map((x) => (/^[A-Z-]+$/.test(x) ? x : x.toLowerCase())).join(' ');
    if (struct) { if (struct.depth === 0) struct.comps.push({ name: m[1].toLowerCase(), type }); } else out.push({ name: m[1].toLowerCase(), def: type });
  }
  return out;
}

function parseFile(path) {
  const { header, list, impl } = statements(path);
  if (!header) return { name: null, methods: [] };
  const name = /^(?:CLASS|INTERFACE)\s+(\S+)/i.exec(header.text)[1].toLowerCase();
  const methods = []; const types = [];
  for (const st of list) {
    let m;
    if (/^TYPES\b/i.test(st.text)) { types.push(...parseTypes(st.text)); continue; }
    if (!(m = /^(CLASS-METHODS|METHODS):?\s+(.*)$/i.exec(st.text))) continue;
    const isStatic = /^CLASS-/i.test(m[1]);
    const mm = /^(\S+)\s*(.*)$/.exec(m[2]);
    const mname = mm[1].toLowerCase();
    if (/\bREDEFINITION\b/i.test(mm[2]) || mname === 'class_constructor') continue;
    methods.push({ name: mname, isStatic, text: docText(st.doc), paramText: docParams(st.doc), line: st.line, implLine: impl.get(mname) || null, ...parseParams(mm[2]) });
  }
  return { name, classDoc: docText(header.doc), methods, types, path: relative(root, path).replace(/\\/g, '/') };
}

// a test include as statements, the literals untouched: [{ text, mask, method }]
// mask is the text with every character of a literal blanked - what is found
// in it is code. method is the test method the statement stands in.
function testStatements(path) {
  const out = []; let text = ''; let mask = ''; let method = '';
  const add = (ch, code) => { text += ch; mask += code ? ch : ' '; };
  const end = () => {
    const t = text.trim(); const k = mask.trim(); text = ''; mask = '';
    if (!t) return;
    const m = /^METHOD\s+([A-Za-z0-9_~]+)$/i.exec(t);
    if (m) { method = m[1].toLowerCase(); return; }
    out.push({ text: t, mask: k.padEnd(t.length), method });
  };
  // a literal ends in its line; inside | | a { } holds code again and may span lines
  const mode = [];
  for (const line of readFileSync(path, 'utf8').split(/\r?\n/)) {
    if (line.startsWith('*') && !mode.length) continue;
    for (let i = 0; i < line.length; i++) {
      const ch = line[i]; const m = mode[mode.length - 1];
      if (m === "'" || m === '`') {
        if (ch !== m) add(ch, false); else if (line[i + 1] === m) { add(ch, false); add(line[++i], false); } else { add(ch, true); mode.pop(); }
        continue;
      }
      if (m === '|') {
        if (ch === '\\' && i + 1 < line.length) { add(ch, false); add(line[++i], false); } else if (ch === '|') { add(ch, true); mode.pop(); } else if (ch === '{') { add(ch, true); mode.push('{'); } else add(ch, false);
        continue;
      }
      if (ch === '"') break;
      if (ch === "'" || ch === '`' || ch === '|') { add(ch, true); mode.push(ch); continue; }
      if (m === '{' && ch === '}') { add(ch, true); mode.pop(); continue; }
      if (!m && ch === '.' && (i + 1 === line.length || /\s/.test(line[i + 1]))) { end(); continue; }
      if (/\s/.test(ch)) { if (text && !/\s$/.test(text)) add(' ', true); continue; }
      add(ch, true);
    }
    while (mode.length && mode[mode.length - 1] !== '{') mode.pop();
    if (text && !/\s$/.test(text)) add(' ', true);
  }
  return out;
}

// the call that starts at `from` and opens its bracket at `open`: up to the bracket that closes it
function callEnd(mask, open) {
  let depth = 0;
  for (let i = open; i < mask.length; i++) {
    if (mask[i] === '(') depth++;
    else if (mask[i] === ')' && --depth === 0) return i + 1;
  }
  return -1;
}

// name = value pairs between the brackets of a call: { name: value }, null for a call without names
function namedArgs(text, mask) {
  const open = mask.indexOf('('); const close = callEnd(mask, open);
  if (open < 0 || close < 0) return null;
  const out = {}; let depth = 0; let name = null; let from = 0;
  const re = /[()]| ([a-z0-9_]+) = /gi; re.lastIndex = open + 1;
  const inner = mask.slice(0, close - 1);
  let m; const marksAt = [];
  while ((m = re.exec(inner))) {
    if (m[0] === '(') depth++; else if (m[0] === ')') depth--;
    else if (depth === 0) { marksAt.push({ name: m[1].toLowerCase(), at: m.index, value: m.index + m[0].length }); re.lastIndex = m.index + m[0].length - 1; }
  }
  // the first name follows the opening bracket directly: `( exp = ...`
  const first = /^\( ?([a-z0-9_]+) = /i.exec(mask.slice(open));
  if (first) marksAt.unshift({ name: first[1].toLowerCase(), at: open, value: open + first[0].length });
  const seen = new Set(); const list = marksAt.filter((k) => !seen.has(k.value) && seen.add(k.value)).sort((a, b) => a.value - b.value);
  if (!list.length) return null;
  list.forEach((k, i) => { name = k.name; from = k.value; out[name] = text.slice(from, i + 1 < list.length ? list[i + 1].at : close - 1).trim(); });
  return out;
}

// what a model takes from the unit tests: per method one call that works -
// `class=>method( ... )`, `ref->method( ... )` or `NEW class( ... )` - and, where
// the test compares it with a literal, what it returns.
// -> Map: 'class=>method' / 'class->method' -> { call, result }
function examples(files) {
  const best = new Map();
  // what only the test knows: a local variable, a field symbol, a method of the test class
  const builtin = new Set(['lines', 'strlen', 'xstrlen', 'to_upper', 'to_lower', 'condense', 'repeat', 'xsdbool', 'boolc', 'substring', 'replace', 'concat_lines_of', 'shift_left', 'shift_right', 'reverse', 'escape', 'find', 'count', 'abs', 'sign', 'ceil', 'floor', 'round', 'nmax', 'nmin', 'line_exists', 'line_index', 'utclong_current', 'segment', 'translate', 'cmax', 'cmin', 'ipow', 'frac', 'trunc', 'match', 'matches', 'contains', 'numofchar', 'substring_after', 'substring_before', 'to_mixed', 'from_mixed', 'bit-set', 'char_off']);
  const local = (mask) => /\b(l[a-z]{1,2}_[a-z0-9_]+|l[vxosrt]|me)\b|<[a-z0-9_]+>/i.test(mask)
    || [...mask.matchAll(/(?<![>\w])([a-z_][a-z0-9_]*)\(/g)].some((m) => !builtin.has(m[1]));
  const simple = (v) => v.length <= 80 && !local(v.replace(/`[^`]*`|'[^']*'/g, '``'));
  const expectsError = /rais|invalid|wrong|error|fail|illegal|unknown|reject|refus|not_found|missing|denied/;
  for (const path of files) {
    const own = /([a-z0-9_]+)\.clas\.testclasses\.abap$/i.exec(path)?.[1].toLowerCase();
    const list = testStatements(path);
    list.forEach((st, n) => {
      const next = list[n + 1];
      // a call that is followed by `fail( )` is one the test expects to raise
      if (next && next.method === st.method && /^cl_abap_unit_assert=>fail\(/i.test(next.mask)) return;
      const re = /\b([a-z0-9_]+)=>([a-z0-9_]+)\(|(\b[a-z0-9_]+|\))->([a-z0-9_~]+)\(|\bNEW ([a-z0-9_]+)\(/gi;
      let m;
      while ((m = re.exec(st.mask))) {
        let key; let from = m.index; let lead = '';
        if (m[1]) { if (/^cl_abap_unit_assert$/i.test(m[1])) continue; key = `${m[1]}=>${m[2]}`.toLowerCase(); }
        else if (m[5]) key = `${m[5].toLowerCase()}->constructor`;
        else { if (!own) continue; key = `${own}->${m[4].toLowerCase()}`; if (m[3] === ')') { from = m.index + 1; lead = '...'; } }
        const end = callEnd(st.mask, m.index + m[0].length - 1);
        if (end < 0) continue;
        const call = lead + st.text.slice(from, end); const mask = st.mask.slice(from, end);
        if (call.length > 240) continue;
        // what the test expects of it: assert_equals( exp = <literal> act = <call> ), assert_true( <call> ), ...
        let result = null;
        const a = /^cl_abap_unit_assert=>assert_(equals|true|false|initial|not_initial)\(/i.exec(st.mask);
        if (a && !lead) {
          const args = namedArgs(st.text, st.mask) || { act: st.text.slice(st.mask.indexOf('(') + 1, callEnd(st.mask, st.mask.indexOf('(')) - 1).trim() };
          if (args.act === call) {
            const kind = a[1].toLowerCase();
            if (kind === 'equals') { if (args.exp && simple(args.exp)) result = args.exp; }
            else result = { true: 'abap_true', false: 'abap_false', initial: 'initial', not_initial: 'not initial' }[kind];
          }
        }
        // the better call: not from a test of an error, without local variables, with a result that says
        // something, with named parameters, the longer one (up to 120 characters) - the first of equals
        const named = (mask.match(/ [a-z0-9_]+ = /gi) || []).length;
        const empty = result === null || /^(``|''|initial|0)$/.test(result);
        const score = [expectsError.test(st.method) ? 1 : 0, lead ? 1 : 0, local(mask.replace(/^[a-z0-9_]+(=>|->)[a-z0-9_~]+\(/i, '(')) ? 1 : 0, result === null ? 1 : 0, empty ? 1 : 0, -Math.min(named, 4), -Math.min(call.length, 120)];
        const old = best.get(key);
        const d = old ? score.findIndex((v, i) => v !== old.score[i]) : 0;
        if (!old || (d >= 0 && score[d] < old.score[d])) best.set(key, { call, result, score });
      }
    });
  }
  return best;
}

const hidden = new Set(cfg.commonParams || []);
const names = (list, texts) => list.filter((p) => !hidden.has(p.name))
  .map((p) => ({ name: p.optional ? `[${p.name}]` : p.name, type: p.type + (p.def !== null ? ` = ${p.def}` : ''),
                 ...(texts[p.name] ? { text: texts[p.name] } : {}) }));

// classes -> [{ group, name, what, path, topics: [{ title, methods: [{ name, text, doc, marks, ins, outs, instance }] }] }]
// text is the first sentence of the ABAP Doc, doc all of it, marks the labels of the marks it matches
function model() {
  const files = walk(join(root, 'src')).filter((f) => !cfg.exclude.some((e) => relative(root, f).replace(/\\/g, '/').startsWith(e)));
  const classes = files.map(parseFile).filter((c) => c.name && c.methods.length);
  const calls = examples(files.map((f) => f.replace(/\.abap$/, '.testclasses.abap')).filter((f) => existsSync(f)));
  const example = (c, m) => {
    const e = calls.get(m.isStatic ? `${c.name}=>${m.name}` : `${c.name}->${m.name}`);
    return e ? { example: { call: e.call, ...(e.result !== null ? { result: e.result } : {}) } } : {};
  };
  const out = []; const problems = [];
  for (const g of cfg.groups) {
    for (const c of classes.filter((x) => !x.used && x.path.startsWith(g.path))) {
      c.used = true;
      const what = cfg.classText?.[c.name] || c.classDoc.split(/(?<=[a-z)])[.:]\s/)[0].replace(/\.$/, '');
      if (!what) problems.push(`${c.name}: no ABAP Doc in front of its definition and no classText in .github/api-doc.json`);
      const anyInstance = c.methods.some((m) => !m.isStatic && m.name !== 'constructor');
      const methods = c.methods.map((m) => {
        if (!m.text) problems.push(`${c.name}=>${m.name}: no ABAP Doc`);
        return { name: m.name, text: brief(m.text), doc: m.text, marks: marks.filter((k) => k.re.test(m.text)).map((k) => k.label),
                 instance: anyInstance && !m.isStatic, line: m.line, implLine: m.implLine,
                 ins: names([...m.IMPORTING, ...m.CHANGING], m.paramText),
                 outs: names([...m.EXPORTING, ...m.CHANGING, ...m.RETURNING], m.paramText), ...example(c, m) };
      });
      const spec = cfg.topics?.[c.name];
      let topics = [{ title: '', methods }];
      if (spec) {
        topics = spec.map((t) => ({ title: t.title, prefixes: t.prefixes, methods: [] }));
        const other = { title: 'Other', methods: [] };
        for (const m of methods) {
          // the longest prefix wins, so `bal_` and `b` can both be named
          let best = null; let len = -1;
          for (const t of topics) for (const p of t.prefixes) if (m.name.startsWith(p) && p.length > len) { best = t; len = p.length; }
          (best || other).methods.push(m);
        }
        topics = [...topics, other].filter((t) => t.methods.length);
      }
      out.push({ group: g.title, name: c.name, what, path: c.path, count: methods.length, topics, types: c.types });
    }
  }
  const left = classes.filter((c) => !c.used).map((c) => c.name);
  if (left.length) problems.push(`in no group of .github/api-doc.json: ${left.join(', ')}`);
  return { classes: out, problems };
}

const code = (list) => list.map((p) => `\`${p.name}\` ${esc(p.type)}`).join('<br>');
const typeDef = (t) => (t.comps ? t.comps.map((c) => `\`${c.name}\` ${esc(c.type)}`).join('<br>') : esc(t.def));
const slug = (s) => s.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
// the marks a row adds behind its text: those the text does not name itself
const added = (m) => m.marks.filter((l) => !m.text.toLowerCase().includes(l.toLowerCase()));
const behind = (m) => (added(m).length ? `${/[.!?]$/.test(m.text) ? '' : '.'}${added(m).map((l) => ` **${l}.**`).join('')}` : '');
const typesTable = (c) => [`### <a id="${slug(`${c.name} types`)}"></a>Types`, '', '| Type | Definition |', '|---|---|',
  ...c.types.map((t) => `| \`${t.name}\` | ${typeDef(t)} |`), ''];

function markdown(classes) {
  const out = [`# ${cfg.title}`, '', ...cfg.intro.flatMap((p) => [p, '']), '## How to read this', ''];
  out.push('- One section per class, one row per public method, in the order of the source.');
  out.push('- **In** are the importing and changing parameters, **Out** the exporting, changing and returning ones, each with its type. `[name]` is optional, `= value` its default.');
  out.push('- A type `ty_...` is a public type of the same class, listed under **Types** at the end of its section; `class=>ty_...` is one of another class.');
  out.push('- Every method is static unless its row says *instance*.');
  for (const k of marks) out.push(`- **${k.label}** behind a text: ${k.note}`);
  for (const l of cfg.notes || []) out.push(`- ${l}`);
  out.push('- This file is generated from the ABAP Doc of the classes (`npm run api`). Change the comment in the class, not this file.', '');
  out.push('## Classes', '', '| Area | Class | What it is for | Methods |', '|---|---|---|---|');
  for (const c of classes) out.push(`| ${c.group} | [\`${c.name}\`](#${c.name}) | ${esc(c.what)} | ${c.count} |`);
  out.push('');
  for (const c of classes) {
    out.push(`## ${c.name}`, '', `${c.what}. Source: [${c.path}](${c.path})`, '');
    if (c.topics.length > 1) out.push(c.topics.map((t) => `[${t.title}](#${slug(`${c.name} ${t.title}`)})`).join(' · '), '');
    for (const t of c.topics) {
      if (t.title) out.push(`### <a id="${slug(`${c.name} ${t.title}`)}"></a>${t.title}`, '');
      out.push('| Method | What it does | In | Out |', '|---|---|---|---|');
      for (const m of t.methods) out.push(`| \`${m.name}\`${m.instance ? ' *(instance)*' : ''} | ${esc(m.text)}${behind(m)} | ${code(m.ins)} | ${code(m.outs)} |`);
      out.push('');
    }
    if (c.types.length) out.push(...typesTable(c));
  }
  return out.join('\n');
}

// the same methods, nothing shortened: the whole ABAP Doc of each method, the
// text of each parameter and a call from the unit tests - what a reader needs
// who does not open the class
const branch = cfg.branch || 'main';
const fullNotes = () => [...marks.map((k) => `- **${k.label}** in a heading: ${k.note}`), ...(cfg.notes || []).map((l) => `- ${l}`)];
const fullRead = [
  '- One entry per public method, in the order of the source: its name, the whole ABAP Doc of the method, its parameters and, where the unit tests have one, a call - with what it returns behind `->`.',
  '- `in` are the importing and changing parameters, `out` the exporting, changing and returning ones, each with its type and, where the class has one, its text. `[name]` is optional, `= value` its default.',
  '- A type `ty_...` is a public type of the same class, listed under **Types**; `class=>ty_...` is one of another class.',
  '- Every method is static unless its heading says *instance*.'];
function fullMethod(m) {
  const param = (dir, p) => `- ${dir} \`${p.name}\` ${esc(p.type)}${p.text ? ` - ${esc(p.text)}` : ''}`;
  const tags = [...(m.instance ? ['instance'] : []), ...m.marks];
  const out = [`#### \`${m.name}\`${tags.length ? ` *(${tags.join(', ')})*` : ''}`, '', esc(m.doc), ''];
  const list = [...m.ins.map((p) => param('in', p)), ...m.outs.map((p) => param('out', p))];
  if (list.length) out.push(...list, '');
  if (m.example) out.push('```abap', `${m.example.call}${m.example.result ? ` " -> ${m.example.result}` : ''}`, '```', '');
  return out;
}
const sourceLine = (c) => `${c.what}. Source: [${c.path}](${cfg.repository}/blob/${branch}/${c.path})`;

function full(classes) {
  const out = [`# ${cfg.title} - every method in full`, '', ...cfg.intro.flatMap((p) => [p, '']), '## How to read this', '',
    '- One section per class.', ...fullRead, ...fullNotes(),
    `- This file is generated from the ABAP Doc and the unit tests of the classes. The same methods with one line each: [API.md](${cfg.repository}/blob/${branch}/API.md).`, ''];
  for (const c of classes) {
    out.push(`## ${c.name}`, '', sourceLine(c), '');
    for (const t of c.topics) {
      if (t.title) out.push(`### <a id="${slug(`${c.name} ${t.title}`)}"></a>${t.title}`, '');
      for (const m of t.methods) out.push(...fullMethod(m));
    }
    if (c.types.length) out.push(...typesTable(c));
  }
  return out.join('\n');
}

// one file per topic of a class (per class, where it has no topics): the same
// entries as in api-full.md and of the types only those its methods name
const topicFile = (c, t) => `api/${c.name.replace(cfg.navStrip || '', '')}${t.title ? `-${slug(t.title)}` : ''}.md`;
function typesUsed(c, methods) {
  const byName = new Map(c.types.map((t) => [t.name, t]));
  const used = new Set(); const todo = [];
  const scan = (text) => { for (const m of String(text).matchAll(/(=>)?\bty_[a-z0-9_]+/g)) if (!m[1] && byName.has(m[0]) && !used.has(m[0])) { used.add(m[0]); todo.push(m[0]); } };
  for (const m of methods) for (const p of [...m.ins, ...m.outs]) scan(p.type);
  while (todo.length) { const t = byName.get(todo.pop()); scan(t.comps ? t.comps.map((x) => x.type).join(' ') : t.def); }
  return c.types.filter((t) => used.has(t.name));
}
function topic(c, t) {
  const out = [`# ${c.name}${t.title ? ` - ${t.title}` : ''}`, '', sourceLine(c), '', ...fullRead, ...fullNotes(),
    `- One topic of ${cfg.title}; all of them are listed in [llms.txt](../llms.txt).`, ''];
  for (const m of t.methods) out.push(...fullMethod(m));
  const types = typesUsed(c, t.methods);
  if (types.length) out.push('## Types', '', '| Type | Definition |', '|---|---|', ...types.map((x) => `| \`${x.name}\` | ${typeDef(x)} |`), '');
  return out.join('\n');
}

// llms.txt: what there is to read, for a language model - the documents, the
// rules of the configuration and one line per topic with the names of its methods
function llms(classes) {
  const page = cfg.page ? cfg.page.replace(/\/?$/, '/') : '';
  const raw = `${cfg.repository.replace('https://github.com/', 'https://raw.githubusercontent.com/')}/${branch}`;
  const out = [`# ${cfg.title}`, '', `> ${cfg.intro[0]}`, '', ...cfg.intro.slice(1).flatMap((p) => [p, '']), '## Documents', '',
    `- [API.md](${raw}/API.md): every public method in one row - what it does, its parameters and their types`,
    `- [api-full.md](${page}api-full.md): every method in full - its whole ABAP Doc, the text of each parameter, a call from the unit tests`,
    `- [api.json](${page}api.json): both as data, with the line of every method in its class`, ''];
  if (marks.length || (cfg.notes || []).length) out.push('## How to read them', '', ...marks.map((k) => `- **${k.label}**: ${k.note}`), ...(cfg.notes || []).map((l) => `- ${l}`), '');
  if ((cfg.rules || []).length) out.push('## Rules', '', ...cfg.rules.map((l) => `- ${l}`), '');
  out.push('## Topics', '', 'One file per topic, every method in full - read the one the task needs:', '');
  for (const c of classes) for (const t of c.topics) {
    out.push(`- [${c.name.replace(cfg.navStrip || '', '')}${t.title ? `: ${t.title}` : ''}](${page}${topicFile(c, t)}): ${t.title ? '' : `${c.what} - `}${t.methods.map((m) => m.name).join(', ')}`);
  }
  out.push('');
  return out.join('\n');
}

const h = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
// `code` and [text](url) of the config texts
const inline = (s) => h(s).replace(/`([^`]+)`/g, '<code>$1</code>').replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>')
  .replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<a href="$2">$1</a>');

function html(classes) {
  const total = classes.reduce((a, c) => a + c.count, 0);
  const params = (list) => list.map((p) => `<div><code>${h(p.name)}</code> <span class="t">${h(p.type)}</span></div>`).join('');
  const nav = []; let last = null;
  for (const c of classes) {
    if (c.group !== last) { nav.push(`<h4>${h(c.group)}</h4>`); last = c.group; }
    nav.push(`<a href="#${c.name}">${h(c.name.replace(cfg.navStrip || '', ''))}<span>${c.count}</span></a>`);
    if (c.topics.length > 1) for (const t of c.topics) nav.push(`<a class="sub" href="#${slug(`${c.name} ${t.title}`)}">${h(t.title)}<span>${t.methods.length}</span></a>`);
  }
  const body = [];
  for (const c of classes) {
    // ?plain=1: GitHub then shows the file as source, where a line anchor always lands
    const src = `${cfg.repository}/blob/${cfg.branch || 'main'}/${c.path}?plain=1`;
    body.push(`<section class="class" id="${c.name}"><h2>${h(c.name)}</h2>`);
    body.push(`<p class="what">${inline(c.what)}. <a href="${cfg.repository}/blob/main/${c.path}">Source</a></p>`);
    for (const t of c.topics) {
      body.push(`<div class="topic"${t.title ? ` id="${slug(`${c.name} ${t.title}`)}"` : ''}>`);
      if (t.title) body.push(`<h3>${h(t.title)}</h3>`);
      body.push('<table><thead><tr><th>Method</th><th>What it does</th><th>In</th><th>Out</th></tr></thead><tbody>');
      for (const m of t.methods) {
        body.push(`<tr data-s="${h(`${m.name} ${m.text} ${m.marks.join(' ')}`.toLowerCase())}"><td><a class="m" href="${src}#L${m.line}" title="Definition in ${h(c.path)}"><code>${h(m.name)}</code></a>${m.instance ? ' <i>instance</i>' : ''}<div class="go"><a href="${src}#L${m.line}">definition</a>${m.implLine ? ` · <a href="${src}#L${m.implLine}">implementation</a>` : ''}</div></td><td>${h(m.text)}${added(m).map((l) => ` <span class="mark">${h(l)}</span>`).join('')}</td><td>${params(m.ins)}</td><td>${params(m.outs)}</td></tr>`);
      }
      body.push('</tbody></table></div>');
    }
    if (c.types.length) {
      body.push('<details class="types"><summary>Types (' + c.types.length + ')</summary><table><thead><tr><th>Type</th><th>Definition</th></tr></thead><tbody>');
      for (const t of c.types) {
        const def = t.comps ? t.comps.map((x) => `<div><code>${h(x.name)}</code> <span class="t">${h(x.type)}</span></div>`).join('') : `<span class="t">${h(t.def)}</span>`;
        body.push(`<tr><td><code class="m">${h(t.name)}</code></td><td>${def}</td></tr>`);
      }
      body.push('</tbody></table></details>');
    }
    body.push('</section>');
  }
  const notes = ['<b>In</b> are the importing and changing parameters, <b>Out</b> the exporting, changing and returning ones, each with its type. <code>[name]</code> is optional, <code>= value</code> its default.',
    'A method name opens its <b>definition</b> in the class on GitHub, the link below it the <b>implementation</b>.',
    'A type <code>ty_...</code> is a public type of the same class, listed under <b>Types</b> at the end of its section.',
    'Every method is static unless its row says <i>instance</i>.',
    ...marks.map((k) => `<span class="mark">${h(k.label)}</span> behind a text: ${inline(k.note)}`),
    ...(cfg.notes || []).map(inline),
    'A row is the first sentence of the ABAP Doc of its method. Every method in full, with the text of each parameter and a call from the unit tests: <a href="api-full.md">api-full.md</a>, as data: <a href="api.json">api.json</a>, for a language model: <a href="llms.txt">llms.txt</a>.'];
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${h(cfg.title)}</title>
<style>
:root { --bg:#fff; --fg:#1f2328; --mute:#59636e; --line:#d1d9e0; --soft:#f6f8fa; --acc:#0969da; }
@media (prefers-color-scheme: dark) { :root { --bg:#0d1117; --fg:#e6edf3; --mute:#9198a1; --line:#3d444d; --soft:#151b23; --acc:#4493f8; } }
* { box-sizing:border-box; }
body { margin:0; background:var(--bg); color:var(--fg); font:15px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",Helvetica,Arial,sans-serif; }
a { color:var(--acc); text-decoration:none; } a:hover { text-decoration:underline; }
code { font:13px ui-monospace,SFMono-Regular,Menlo,Consolas,monospace; }
.layout { display:grid; grid-template-columns:270px minmax(0,1fr); }
nav { position:sticky; top:0; height:100vh; overflow:auto; padding:20px 16px; border-right:1px solid var(--line); background:var(--soft); }
nav .name { font-weight:600; font-size:17px; margin-bottom:12px; }
nav h4 { margin:16px 0 4px; font-size:11px; letter-spacing:.06em; text-transform:uppercase; color:var(--mute); }
nav a { display:flex; justify-content:space-between; gap:8px; padding:2px 6px; border-radius:6px; color:var(--fg); font:13px ui-monospace,SFMono-Regular,Menlo,Consolas,monospace; }
nav a span { color:var(--mute); }
nav a.sub { padding-left:18px; font:13px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",Helvetica,Arial,sans-serif; color:var(--mute); }
nav a:hover { background:var(--line); text-decoration:none; }
main { padding:32px 40px 80px; max-width:1300px; }
h1 { margin:0 0 8px; font-size:30px; }
.intro p { margin:0 0 10px; max-width:860px; }
.notes { margin:14px 0 22px; padding:12px 16px 12px 34px; background:var(--soft); border:1px solid var(--line); border-radius:8px; color:var(--mute); font-size:14px; max-width:860px; }
#q { width:100%; max-width:860px; padding:10px 14px; font-size:15px; color:var(--fg); background:var(--bg); border:1px solid var(--line); border-radius:8px; }
#q:focus { outline:2px solid var(--acc); outline-offset:-1px; }
#n { margin:6px 2px 0; color:var(--mute); font-size:13px; }
h2 { margin:44px 0 4px; padding-top:8px; font:600 20px ui-monospace,SFMono-Regular,Menlo,Consolas,monospace; overflow-wrap:anywhere; }
.what { margin:0 0 12px; color:var(--mute); }
h3 { margin:22px 0 6px; font-size:15px; }
table { width:100%; border-collapse:collapse; font-size:14px; }
th { text-align:left; font-weight:600; color:var(--mute); font-size:12px; padding:6px 10px; border-bottom:1px solid var(--line); }
td { padding:6px 10px; border-bottom:1px solid var(--line); vertical-align:top; }
td:first-child { white-space:nowrap; } td:nth-child(2) { min-width:260px; }
td:nth-child(3), td:nth-child(4) { width:24%; overflow-wrap:anywhere; }
.t { color:var(--mute); font:12px ui-monospace,SFMono-Regular,Menlo,Consolas,monospace; }
details.types { margin-top:14px; } details.types summary { cursor:pointer; color:var(--mute); font-size:14px; } details.types td:nth-child(2) { width:auto; }
.m, .m code { color:var(--acc); font-weight:600; }
.go { font-size:12px; margin-top:2px; } .go, .go a { color:var(--mute); } .go a:hover { color:var(--acc); }
i { color:var(--mute); font-size:12px; }
.mark { display:inline-block; padding:0 7px; border:1px solid var(--line); border-radius:10px; color:var(--mute); font-size:11px; white-space:nowrap; }
[hidden] { display:none !important; }
@media (max-width:900px) { .layout { display:block; } nav { position:static; height:auto; border-right:0; border-bottom:1px solid var(--line); } main { padding:20px 14px 60px; } td:first-child { white-space:normal; } }
</style>
</head>
<body>
<div class="layout">
<nav><div class="name">${h(cfg.title)}</div><a href="${cfg.repository}">GitHub repository</a>${nav.join('')}</nav>
<main>
<h1>${h(cfg.title)}</h1>
<div class="intro">${cfg.intro.map((p) => `<p>${inline(p)}</p>`).join('')}</div>
<ul class="notes">${notes.map((n) => `<li>${n}</li>`).join('')}</ul>
<input id="q" type="search" placeholder="Search ${total} methods - name or description" autocomplete="off" autofocus>
<div id="n">${classes.length} classes, ${total} methods</div>
${body.join('\n')}
</main>
</div>
<script>
const q = document.getElementById('q'), n = document.getElementById('n');
const rows = [...document.querySelectorAll('.topic tbody tr')];
q.addEventListener('input', () => {
  const words = q.value.toLowerCase().split(/\\s+/).filter(Boolean);
  let hit = 0;
  for (const r of rows) { const ok = words.every((w) => r.dataset.s.includes(w)); r.hidden = !ok; if (ok) hit++; }
  for (const t of document.querySelectorAll('.topic')) t.hidden = !t.querySelector('tbody tr:not([hidden])');
  for (const s of document.querySelectorAll('section.class')) s.hidden = !s.querySelector('.topic tbody tr:not([hidden])');
  n.textContent = words.length ? hit + ' of ${total} methods' : '${classes.length} classes, ${total} methods';
});
</script>
</body>
</html>
`;
}

const { classes, problems } = model();
const total = classes.reduce((a, c) => a + c.count, 0);
const arg = (name) => { const i = process.argv.indexOf(name); return i < 0 ? null : process.argv[i + 1]; };
const target = join(root, 'API.md');
if (process.argv.includes('--missing')) {
  for (const p of problems) console.log(p);
  process.exit(problems.length ? 1 : 0);
}
if (problems.length) {
  console.error(problems.join('\n'));
  process.exit(1);
}
const text = markdown(classes);
if (process.argv.includes('--check')) {
  if (!existsSync(target) || readFileSync(target, 'utf8') !== text) {
    console.error('API.md is not current - run `npm run api` and commit the result.');
    process.exit(1);
  }
  console.log(`API.md is current (${classes.length} classes, ${total} methods).`);
} else if (arg('--html')) {
  const dir = join(root, arg('--html'));
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, 'index.html'), html(classes));
  writeFileSync(join(dir, 'api.json'), `${JSON.stringify({ title: cfg.title, repository: cfg.repository, notes: cfg.notes || [],
    marks: marks.map((k) => ({ label: k.label, note: k.note })), classes }, null, 1)}\n`);
  writeFileSync(join(dir, 'api-full.md'), full(classes));
  mkdirSync(join(dir, 'api'), { recursive: true });
  let files = 0;
  for (const c of classes) for (const t of c.topics) { writeFileSync(join(dir, topicFile(c, t)), topic(c, t)); files++; }
  writeFileSync(join(dir, 'llms.txt'), llms(classes));
  console.log(`${arg('--html')}/index.html, api.json, api-full.md, llms.txt and ${files} topic files written (${classes.length} classes, ${total} methods).`);
} else {
  writeFileSync(target, text);
  console.log(`API.md written (${classes.length} classes, ${total} methods).`);
}
