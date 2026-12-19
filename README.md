[![ABAP_STANDARD](https://github.com/abap-util/technical-api/actions/workflows/ABAP_STANDARD.yaml/badge.svg)](https://github.com/abap-util/technical-api/actions/workflows/ABAP_STANDARD.yaml)
[![ABAP_CLOUD](https://github.com/abap-util/technical-api/actions/workflows/ABAP_CLOUD.yaml/badge.svg)](https://github.com/abap-util/technical-api/actions/workflows/ABAP_CLOUD.yaml)
[![ABAP_702](https://github.com/abap-util/technical-api/actions/workflows/ABAP_702.yaml/badge.svg)](https://github.com/abap-util/technical-api/actions/workflows/ABAP_702.yaml)
<br>
[![test_unit](https://github.com/abap-util/technical-api/actions/workflows/test_unit.yaml/badge.svg)](https://github.com/abap-util/technical-api/actions/workflows/test_unit.yaml)
[![test_rename](https://github.com/abap-util/technical-api/actions/workflows/test_rename.yaml/badge.svg)](https://github.com/abap-util/technical-api/actions/workflows/test_rename.yaml)
[![auto_downport](https://github.com/abap-util/technical-api/actions/workflows/auto_downport.yaml/badge.svg)](https://github.com/abap-util/technical-api/actions/workflows/auto_downport.yaml)

# abap-util
A wrapper around the SAP environment: static ABAP methods in front of the kernel classes, function modules and released APIs of the system - and, in one document, what an AI needs to read to know what it can use of an SAP system

**[API](https://abap-util.github.io/technical-api/)** - every class and method with one line on what it does ([API.md](API.md) is the same in the repository) · [Guides](https://abap-util.github.io/docs/)

#### What It Is
technical-api adds no functionality of its own to a system. It puts one call signature in front of what the SAP environment already offers and decides at runtime which implementation to call - `cl_abap_context_info` on ABAP Cloud, `USR01` on-premise. Whatever does not exist in every target is called by name, so one source activates on NetWeaver 7.02, Standard ABAP and ABAP Cloud, and a failed call ends in one exception, `zabaputil_cx_util_util_error`.

#### Feed It to an AI
A language model that writes ABAP does not know what a system offers: it guesses the names of function modules, mixes up releases and calls on ABAP Cloud what only Standard ABAP has. The API of this repository tells it - every method with what it does, its parameters and what they take, what happens when it fails, and a call that works:

| Give the model | What it is |
|---|---|
| [llms.txt](https://abap-util.github.io/technical-api/llms.txt) | the entry point: the documents, the rules below and one line per topic with the names of its methods - about 19 KB |
| [API.md](https://raw.githubusercontent.com/abap-util/technical-api/main/API.md) | the whole API as Markdown, one row per method - about 150 KB, small enough for the context of a current model |
| [api/&lt;topic&gt;.md](https://abap-util.github.io/technical-api/llms.txt) | one file per topic (JSON, locks, transports, ...), every method in full: its whole ABAP Doc, the text of each parameter, a call from the unit tests with what it returns - 4 to 52 KB each, listed in `llms.txt` |
| [api-full.md](https://abap-util.github.io/technical-api/api-full.md) | all topics in one file - about 430 KB |
| [api.json](https://abap-util.github.io/technical-api/api.json) | all of it as data, with the line of every method in its class |

Put `llms.txt` or `API.md` where the assistant reads it - the instruction file of a project (`AGENTS.md`, `CLAUDE.md`), a knowledge base, or the prompt - together with a rule like this one:

```text
For everything that touches the SAP system - user and system data, JSON, HTTP, files, locks,
application log, transports, RFC, IDocs - use a method of abap-util instead of calling a kernel
class, a function module or a table yourself. Look the method up in API.md, never guess a name
or a parameter, and read its entry in the topic file (llms.txt lists them) before you write the
call. A method marked "Standard ABAP only" raises on ABAP Cloud - do not call it there. A method
marked "Not verified on a system" has not run on an SAP system yet - say so when you use it.
If no method fits, say so.
```

A row of `API.md` is one sentence, and it says behind that sentence what a model must not miss: **Standard ABAP only** for a method that raises on ABAP Cloud, **Not verified on a system** for one that has not run on an SAP system yet. Everything else is in the topic files, so the model does not have to open a class of more than 40,000 lines: what a parameter takes, when a method raises and when it answers with an empty result, and one call taken from the unit tests - it compiles, and where the test compares it with a literal, the result stands behind it.

In a project that works with a renamed, trimmed copy (see below), the model calls the copy. A method the copy lacks is added with one command, run in a checkout of this repository - it brings the private helpers, the types, the constants and the class data the method needs, renamed like the copy:

```bash
node .github/scripts/extract.mjs json_stringify uuid_get_c32 --add-to ../my-project/src/zmy_cl_abc_util_context.clas.abap --write
```

#### Copy, Don't Depend
abap-util is not installed as a dependency. abapGit has no dependency management, so a project **copies the classes it needs into its own namespace** and ships them with its own code:

* **Rename by one prefix swap** - `zabaputil_<type>_util_` becomes `<prefix>_<type>_<segment>_`: `zabaputil_cl_util_util_context` is `z2ui5_cl_ui5_util_context` in [abap2UI5](https://github.com/abap2UI5/abap2UI5) and `z2ui5_cl_utk_util_context` in [ui-toolkit](https://github.com/abap2UI5-addons/ui-toolkit). Copies of different projects, even of different versions, coexist in one system.
* **Trim the context class** - its copy keeps only the methods the project calls, with their private helpers. Every other class is copied as it is. `node .github/scripts/extract.mjs <method> ...` prints a class with exactly these methods and what they need, `--add-to <copy>` what a copy lacks of it.
* **Develop in the copy, sync back here** - a method a project needs is written into its copy first. What was added or fixed there is merged back, so this repository stays the superset of all methods, unit-tested and linted for all three targets, and every other consumer takes it from here. A fix never lives in one place only: each consumer's CI compares its copies with this repository, the workflow `consumers` here compares the other way.

The rules of the sync are in [AGENTS.md](AGENTS.md).

#### API
`zabaputil_cl_util_util_context` is the façade: more than 500 static methods, sorted by name prefix (`c_` strings, `json_`, `xml_`, `rtti_`, `time_`, `bal_`, `lock_`, `tr_`, `bapi_`, ...). HTTP, language models, persistence, logging, ranges, the XML builder and XLSX each have a class of their own. All of them are listed, with one line per method and its parameters, in the **[API](https://abap-util.github.io/technical-api/)**.

```abap
DATA(lv_json)  = zabaputil_cl_util_util_context=>json_stringify( ls_flight ).
DATA(lv_uuid)  = zabaputil_cl_util_util_context=>uuid_get_c32( ).
DATA(lv_cloud) = zabaputil_cl_util_util_context=>check_abap_cloud( ).
```

#### Installation
For a system that is to have the whole catalog, install via [abapGit](https://abapgit.org):

| Branch | For |
|---|---|
| `main` | NetWeaver 7.50 and higher, S/4HANA, ABAP Cloud |
| `702` | NetWeaver 7.02 to 7.4x - downported from `main` on every push |
| `rename_<name>` | an installation under another name, built on request (see [Renaming](#renaming)) |

Methods that need Standard ABAP (long texts, MIME repository, spool, forms, GOS, BDS, ...) raise `zabaputil_cx_util_util_error` on ABAP Cloud.

#### Renaming
To install abap-util under another name, run the workflow [build_rename](https://github.com/abap-util/technical-api/actions/workflows/build_rename.yaml) with a customer name such as `ZMYUTIL` or a registered namespace such as `/MYNS/`. It swaps the prefix `zabaputil_<type>_util_` for `zmyutil_<type>_` (`zabaputil_cl_util_util_context` becomes `zmyutil_cl_util_context`, `zabaputil_cl_util_ajs` `zmyutil_cl_ajs`) and pushes the result to the branch `rename_<name>`, ready for abapGit. Every object name has at most 30 characters, so even a 10-character name stays within the limit - `test_rename` checks that on every pull request.

#### Development
```bash
npm ci
npm run lint            # abaplint, Standard ABAP (v750)
npm run lint:cloud      # abaplint, ABAP Cloud
npm run downport        # rewrite src/ to 7.02 syntax - what auto_downport pushes to 702
npm run auto_transpile  # transpile to JavaScript
npm run unit            # run the unit tests in Node.js
npm run rename          # rename every object to the longest prefix allowed
npm run api             # write API.md from the ABAP Doc of the classes
npm test                # lint, lint:cloud, rename, api:check, auto_transpile and unit in one go
```
`node .github/scripts/sync-check.mjs --consumer <dir>` compares a consumer's renamed copies with their masters here - which methods changed, which exist only in the copy. `node .github/scripts/mirror-check.mjs --consumer <dir>` does the same for its copy of ajson and S-RTTI.
The rules every change keeps - compatibility with all three targets, the master-catalog contract, the sync-back - are in [AGENTS.md](AGENTS.md).

#### Credits
* [ajson](https://github.com/sbcgua/ajson) (MIT, Copyright (c) 2020 Alexander Tsybulsky) - the classes of `src/00/01`
* [S-RTTI](https://github.com/sandraros/S-RTTI) (MIT, Copyright (c) 2019 sandraros) - the classes of `src/00/02`
* [steampunkification](https://github.com/heliconialabs/steampunkification)

The notices and licences of ajson and S-RTTI are in
[LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt); a project that vendors those classes takes
that file along.

#### Contribution & Support
Pull requests are welcome - bug fixes, new methods and better documentation alike. If you run into a problem, open an issue.
