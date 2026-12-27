# AGENTS.md — AI Assistant Guide for abap-util

> This file follows the cross-tool AGENTS.md convention and is the single
> agent instruction file of this repository — `CLAUDE.md` only points here.

## Project Overview

abap-util provides utility functions for ABAP as class-based methods — strings, JSON/XML/CSV/XLSX, RTTI, messages, logging, locks, calendar, transports, persistence and more. It hides language-version differences between ABAP Cloud and Standard ABAP behind one façade and supports all releases from NW 7.02 to ABAP Cloud.

**License:** MIT
**Language:** English — all code, comments, commit messages, PRs, issues, documentation, and communication must be in English.
**Documentation:** https://abap-util.github.io/docs/

## The Master-Catalog Principle (Superset of All Methods)

This is the most important concept in this repository. Read it before changing anything.

**abap-util is the master catalog for platform-abstraction utilities: it contains all available utility classes with all available methods. Downstream projects do not install it as a dependency — each project decides which classes it needs and embeds a renamed copy of exactly those classes.**

```
abap-util (master catalog, this repo)                Downstream projects (vendored copies)
┌─────────────────────────────────┐
│ zabaputil_cl_util_util_context  │  copy + rename   ┌────────────────────────────────────┐
│  (ALL utility methods,          │ ───────────────→ │ abap2UI5 (src/00/03/):             │
│   full unit test coverage,      │  context class:  │  z2ui5_cl_ui5_util_context (subset)│
│   linted for 7.02/Standard/     │  trim to used    │  z2ui5_cl_ui5_util_http            │
│   Cloud)                        │  methods         │  z2ui5_cx_ui5_util_error           │
│ zabaputil_cl_util_util_http     │ ───────────────→ ├────────────────────────────────────┤
│ zabaputil_cx_util_util_error    │  other classes:  │ ui-toolkit (src/00/):              │
│ ...                             │  copy as-is      │  z2ui5_cl_utk_util_context         │
│                                 │                  │  (subset for it and its addons)    │
└─────────────────────────────────┘                  └────────────────────────────────────┘
        ↑                                                          │
        └── periodic AI sync-back: what was added or fixed in ─────┘
            ANY vendored class downstream is merged into abap-util,
            so the master stays the superset of all methods
```

**Why copies instead of a dependency:**
- abapGit has no dependency management — a hard dependency would force installation order and version pinning on every user. Copies keep every consumer "clone and go".
- Namespace isolation: multiple projects (even on different versions of the utils) can coexist in one system without conflicts.
- The context-class copy only carries the methods the project actually uses instead of the full class.

**How the cycle works:**
1. **Class-level selection:** every project decides which utility classes it needs and vendors a renamed copy of exactly those classes.
2. **Method-level trimming — context class only:** the copy of `zabaputil_cl_util_util_context` is additionally reduced at method level to the methods the project actually uses. Trimming must keep the closure: every private/protected helper a kept method calls (transitively) stays in the copy. All other vendored classes are copied as-is.
3. **New methods are developed locally.** When a project needs a utility method during development that its context-class copy does not have, it is simply written directly into the project's local context class — no upstream round-trip is required. (If the method already exists in this catalog, copy it from here with its helper closure instead of re-implementing it.)
4. **Periodic AI sync-back:** every few weeks an AI compares abap-util with all consumers and merges what was added or fixed downstream into this repository — so abap-util always converges back to the superset of all methods, unit-tested and linted for all targets, and every other consumer can pick them up from here.

   **The rule, both ways: a fix never lives in one place only.** A fix or a method made in a consumer's copy goes up into this repository (with its tests), and every consumer then takes the current state from here - not only the one that made it. A copy that differs from the master is either a sync item (up or down) or named in its manifest as `settled` / `own` with the reason. Each consumer's CI enforces the way up, `consumers.yaml` here the way down (see "Checking a consumer's copies").

   **The sync covers every vendored class, not only the context class.** The context class is where most of the movement is, but a consumer fixes whatever it has a copy of: abap2UI5's `z2ui5_cx_ui5_util_error` and `z2ui5_cl_ui5_util_http` are copies of `zabaputil_cx_util_util_error` and `zabaputil_cl_util_util_http` and drift exactly the same way. Diff each consumer's full set of vendored classes against its master here.

   The class names above are abap2UI5's current ones. They carry a `ui5` segment since that repository's rename (`z2ui5_cl_a2ui5_context` → `z2ui5_cl_ui5_util_context`, `z2ui5_cl_a2ui5_http` → `z2ui5_cl_ui5_util_http`, `z2ui5_cx_a2ui5_error` → `z2ui5_cx_ui5_util_error`) — the same three objects under new names, so an older note written under the pre-rename names is describing the same code. A consumer renaming its copy is expected and costs nothing here; read the consumer's own AGENTS.md for the list that is current at sync time.

   **Two things next to a vendored copy are not sync sources.** A consumer may own classes in the same package that have no master here — abap2UI5's `z2ui5_cl_ui5_util_json_fl` is framework-owned and stays downstream. And abap2UI5's `src/99/01/` (`z2ui5_cl_util`, `z2ui5_cl_util_http`, `z2ui5_cx_util_error`, …) holds frozen pre-vendoring copies that receive no fixes; syncing from them would drag dead code back into the master. Both are excluded — check the consumer's own AGENTS.md for its current list.

   **The sync compares method *bodies*, not just method names.** A consumer that fixes a bug in a method it already has produces no missing method at all, so a name-level diff reports "in sync" while the master keeps shipping the broken implementation to every other consumer. Diff each shared method's body (normalizing the renamed class/exception prefixes), and treat a behavioral difference as a sync item exactly like a missing method. Pure formatting and comment-wording differences are expected — each consumer runs its own formatter config — and are not sync items.

   **A method the master has to keep wider than the consumer's is not drift.** A consumer trims its copy, so a symbol its trim dropped will show up as a body difference forever. Known and settled: `class_constructor` keeps `cv_char_util_charsize`, which abap2UI5 dropped because its trimmed copy has no caller for it and the catalogue has two (the XLSX column-width calculation). Also settled: `uuid_get_c32` keeps its `gv_uuid_failed` re-entrancy guard here, which abap2UI5 dropped (2026-10 full sync). Since the two exception classes of this catalog became one, the constructor of `zabaputil_cx_util_util_error` no longer asks for a uuid either - only the full report does, lazily - so the guard is a safety net now, not a necessity. Record such a case here when it is decided, or the next run re-opens it.

   **Decided in the 2026-11 review (the next sync must not re-open these):**
   - The table lookups of `boolean_check_by_data`, `rtti_check_class_exists`, `rtti_check_class_impl_intf` and `rtti_get_t_attri_by_any` stay `ASSIGN itab[ ... ]` here; abap2UI5 writes them as `READ TABLE ... REFERENCE INTO`, which this repository's lint forbids (`forbidden_statement`). Same behaviour, not a sync item.
   - `xml_srtti_descr` names the S-RTTI mirror by this repository's prefix (`zabaputil_cl_util_srt_type`); a consumer's own prefix there is a rename, not drift.
   - `xml_srtti_parse_pair` does not call `xml_srtti_check_classes` here (decided 2026-12). ui-toolkit's copy does, because the history documents of app-sql-console come back from the database, and records that as `settled`. In the master the check stays opt-in: abap2UI5 restores its drafts through `xml_srtti_parse_pair`, and a draft whose data holds objects of other classes would no longer load. A consumer that reads documents others could write calls `xml_srtti_check_classes` first.
   - `zabaputil_cl_util_util_http=>client_request_cloud` / `client_execute_cloud` call the client, request and response objects by their interface names (`IF_WEB_HTTP_CLIENT~EXECUTE`, `IF_WEB_HTTP_REQUEST~SET_TEXT`, ...). abap2UI5's copy still uses the bare names, which resolve only where the implementing class declares aliases - the master is right, the copy is to be refreshed.
   - `_read_e070` fills `transport` with the request (STRKORR) and `task` with the task (TRKORR), and `bus_tr_add` writes to `task`. Before 2026-11 the two were swapped; a consumer copy that still swaps them is outdated, not ahead.
   - `lang_sap_to_iso` keeps the SAP language key case-sensitive (`c` Catalan, `C` Czech) - never upper-case it.
   - `conv_string_to_number`: with both separators the last one is the decimal separator, one kind several times is a thousands separator, a single separator is the decimal one (`1,000` is 1).
   - A CP row without `*` keeps rendering as the `*low*` token (`filter_get_token_t_by_range_t`), as the test `token_pattern_roundtrip` records - the round trip of such a row is a contains pattern.
   - The BAL methods raise `zabaputil_cx_util_util_error` when a log cannot be written, deleted or read; "no log matches" stays an empty result.
   - `conv_get_xstring_by_data_uri` reads the header: base64 only with `;base64` (or without any `data:...,` prefix), a percent-encoded payload otherwise (`conv_get_file_by_data_uri`). A consumer copy that base64-decodes every payload is outdated, not ahead.
   - A new row of `zabaputil_cl_util_util_db` gets an id derived from its handles (SHA-256 via `hash_string`), so two parallel saves of the same handles cannot insert two rows; a random UUID is only the fallback without a digest class. A consumer copy that always draws a UUID is outdated.
   - `itab_distinct`, `itab_group_sum_by` and `itab_count_by` write a value through a string template (`-5`, never `5-`), and `itab_sort_by` is stable (the row index is the last sort key).
   - A `WHILE` whose condition holds a table expression (`line_exists( ... )`) is written as `DO` with an `EXIT`: the 7.02 downport evaluates such a condition once in front of the loop, and the loop never ends.
   - Never `RETURNING` together with `EXPORTING` or `CHANGING` in one method: bad style, and it does not compile before 7.40 - the downport leaves the declaration and the functional call as they are. `mix_returning` (abaplint.jsonc) refuses the declaration, `parser_702_chaining` (abap_702.jsonc) the call; a method that hands back more than one thing exports all of it (`lock_call_function`).
   - A `CONV #`, `VALUE #` or `NEW #` whose type the downport cannot infer ("Downport CONV, type of # not known") is never only one issue: the downport works through the test classes before the class, carries the open issue over, and then rewrites none of the class's `xsdbool( )`, `CASE` operands or chained calls - a single one in the test classes left more than 200 issues in the class (2026-12). Write the type (`CONV decfloat34( ... )`) wherever the parameter is not of a type the downport sees.
   - The `<leer>` / `!<leer>` rows of `filter_get_token_range_mapping` are no leftover: the popups' range dialog offers them as "empty" / "not empty". `filter_get_range_by_token( '<leer>' )` reads the token as EQ an empty value.
   - `filter_get_multi_by_sql_where` raises `zabaputil_cx_util_util_error` for what a filter cannot say (an OR across fields, IS NULL, NOT in front, a subquery, text behind a literal) instead of dropping or rewriting it. A consumer copy that answers with fewer filters is outdated.
   - `bal_create`, `bal_update`, `bal_delete`, `bal_delete_before` and `mail_send` keep `COMMIT WORK` as the default and take `with_commit = abap_false` for callers that must not commit (RAP handlers). On-premise `bal_delete*` search with BAL_DB_SEARCH and delete the headers (BAL_DB_DELETE has no filter parameter); all keys initial deletes nothing.
   - `db_select_by_name` / `db_count_by_name` take `check_auth` (`auth_check_table_display`: plain name only, S_TABU_DIS for the TDDAT group or `&NC&`, then S_TABU_NAM - the check SE16 makes) and keep it **off** by default: an application reading its own tables must keep working for users without table display authorization. A caller that reads a table the user names (a table browser) switches it on. Taken over from abap2UI5-addons/sapgui (2026-11) together with `auth_check_tcode`, `job_get_log`, `param_get_profile` and `docu_read`.
   - Cloud-only APIs whose methods are interface methods (XCO, the cloud mail and lock APIs) are called through the private `dyn_call`, which finds `IF_...~NAME` on the object's interfaces and types the one importing argument - not by the bare name, which only works where the class declares an alias.
   - `dyn_call` types every input value of `t_param` like its formal parameter as well (`dyn_value`: a reference cast, a structure by component names, a table line by line, a generic parameter as it is) - a dynamic call does not convert, and a string for a CHAR parameter is a runtime error. Calls of released cloud APIs go through it; a getter whose shape differs by release (attribute or `GET_` method) is read with `dyn_text` and a list of names.
   - A type or class that may be missing is described with `rtti_describe_by_name` (raises `zabaputil_cx_util_util_error`), never with a functional `describe_by_name( ... )`: TYPE_NOT_FOUND is a classic exception that no CATCH sees.
   - The application log on ABAP Cloud: a date filter that cannot be set raises (a delete without it would hit every log), the user filter is compared on the header. `bal_create` / `bal_update` return the handle; `second_db_connection` writes and commits through a connection of their own and never commits the caller's work.
   - `bapi_set_material` and `bapi_refresh_buffers` moved to business-api (`zabaputil_cl_bus_ca_bapi=>set_material` / `=>refresh_buffers`, 2026-11): they know the logistics modules (material number fields, delivery/HU/serial buffers) and are no platform abstraction. They are business-api's own code, not a copy - a sync must not bring them back here. The other `bapi_*` methods (messages, LUW, `bapi_call_function`) and `conv_alpha_in` stay.
   - `currency_get_decimals` answers from ISO 4217 (`currency_iso_decimals`) where the currency table cannot be read - not released, not there (the transpiled runtime) - instead of two for every currency; a currency the table does not list keeps SAP's rule, two. Taken over from abap-cloud-gui (2026-12) together with `itab_sort_index` / `itab_sort_by_order` (a stable merge sort over several fields that compares the typed values - `SORT ... BY (otab)` sorts nothing in the transpiled runtime), `conv_string_to_time`, `text_edit_mask`, `c_html_to_text` and the public `csv_escape_cell`.
   - Written for app-basis-tools (2026-12), which makes no SAP call of its own: `ddic_get_table_info` (DD02L, TDDAT, TADIR), `ddic_find_tables`, `sys_get_client_settings` (T000), `bal_get_headers` (BALHDR), `bal_refresh`, `tr_add_table_keys` (E071 / E071K), `rtti_get_ddic_name` and the `owner` of `lock_call_function`. The reads that answer a question a caller asks on every target never raise and stay empty on ABAP Cloud (`ddic_get_table_info`, `sys_get_client_settings`, `bal_refresh`); the others are Standard ABAP only. The tables and fields are those the cockpit read on systems before - none of it can run in the transpiled runtime, so the tests cover the guards only.
   - XLSX: a date cell that is no day of the calendar raises (`31.02.2024`, `03/15/2024` read day first); `00000000` stays an empty date.
   - `bus_search_help_read` resolves the defaults of a search help as the SAP F4 does (`bus_search_help_default`: a quoted literal as it is, `SY-<field>` from the system field, anything else the user's parameter value from USR05 - `GET PARAMETER ID` is no ABAP Cloud statement), adds no default row for a field already restricted, and names the search help in SHLPNAME (abap2UI5-addons/ui-toolkit#37, 2026-12). A consumer copy that takes a default as a literal is outdated.
   - No RAISING clause names `zabaputil_cx_util_util_error` (or any other CX_NO_CHECK): 7.40 and 7.50 refuse it - "The class ... was not derived from either CX_STATIC_CHECK or CX_DYNAMIC_CHECK" - and the class does not activate (abap2UI5-addons/ui-toolkit#57, 2026-12, from the clause of `conv_exit`). The exception propagates without a declaration; the ABAP Doc says in prose that a method raises it, not with `@raising`. `check_syntax` (abaplint.jsonc) refuses it - abaplint/abaplint#4985, from the release after 2.120.137 on. A consumer copy that still declares it is outdated.
   - No `CALL FUNCTION ... DESTINATION` with `PARAMETER-TABLE` / `EXCEPTION-TABLE`: every release below 7.57 refuses a dynamic parameter list in RFC - "Use of PARAMETER-TABLE and EXCEPTION-TABLE is not allowed in RFC and bgRFC" (seen on 7.40 and 7.50; the ABAP keyword documentation lists the two additions for sRFC from 7.57 on, not up to 7.56) - and the class does not activate; abaplint does not check it (abap2UI5-addons/ui-toolkit#73, 2026-12, from `sys_fm_call`). `sys_fm_call` calls in this session only, a remote call writes its parameter list out (`sys_fm_get_interface` reads a remote interface that way), and `rfc_call_dynamic` raises for a destination. A consumer copy whose `sys_fm_call` still takes a destination is outdated.

   **Decided in the 2026-12 fix round (81 findings of a read through every method; the next sync must not re-open these). A consumer copy that still shows the old behaviour is outdated, not ahead:**
   - Wrong input raises `zabaputil_cx_util_util_error` instead of leaving as an exception of the runtime or answering with a wrong value: an invalid pattern in `regex_match` / `regex_find_all` / `regex_replace_all`, a malformed time stamp in the `time_*` conversions (`sy-subrc` of `CONVERT` at 8 or above; an initial time stamp stays an initial result), an invalid date in `cal_add_workdays`, an empty `objectid` in `changdoc_read`, a non-hex character in `uuid_conv_c32_to_c22`, a value without components in `rtti_get_t_attri_by_any` / `itab_get_by_struc` / `filter_get_multi_by_data` / `data_diff`, a missing entry in `filter_update_tokens`, a value that does not convert in `data_set_by_path` / `itab_sum_by` / `itab_group_sum_by`, a structure as cell value or a range that is no table in the XLSX and range classes.
   - Nothing to look for is no error: an empty `sub` leaves `c_cut_at` and `c_replace_all` unchanged, an empty separator in `csv_escape_cell` quotes only for quotes and line breaks, an unbound reference gives an empty answer in `x_get_last_t100`, `rtti_tab_get_relative_name`, `rtti_get_ddic_type_name`, `rtti_get_intfname_by_ref`; a path that ends on a structure or table is an empty text in `data_get_by_path`.
   - `itab_filter_by_val` with only unknown field names leaves the table as it is (as `itab_filter_by_t_range`), `itab_paginate` answers an empty page for a page below 1, field and type names are upper-cased before a lookup (`itab_count_by`, `itab_filter_by_val`, `rtti_check_type_exists`, `rtti_create_tab_by_name`, `rtti_get_t_attri_by_table_name`, `rtti_get_t_ddic_fixed_values`).
   - `rtti_create_data_by_nodes` gives I, DECFLOAT34 and - where the system knows them - INT1, INT2, INT8 and UTCLONG their own type; DECFLOAT16 stays a STRING, because the transpiled runtime has no description of it.
   - Message types are read in any case (`ui5_get_msg_type`, `has_error` / `has_warning` of the log class), `msg_get_collect` leaves out a message without a text, `text_get` takes an ISO language code through `sys_langu`, `cur_get_decimals` is `currency_get_decimals`, `c_to_camel_case` lowers leading capitals as one abbreviation (`HTTPRequest` is `httpRequest`), `check_is_date_valid` refuses an unbroken run of more digits than the format has letters.
   - HTTP and URL: a content type in `t_header` is found in any spelling (`http_header_with_type`), a weak current ETag (`W/"..."`) matches in `http_check_etag_match`, `url_param_get_tab` cuts the fragment behind the query (a query inside the hash - a launchpad intent - is still read), `url_get_authority` reads a protocol-relative value, `file_detect_encoding` names UTF-16 without a byte order mark.
   - `source_method_to_file` and `source_get_method2` drop only the comment character in column 1 (`*` or `"`), never the first character of a line that is no comment.
   - Application log on-premise: only `LOG_NOT_FOUND` is "no log", every other failure of `BAL_DB_SEARCH` raises (a search without any criterion included); `DEL_BEFORE` gets `keep_until_expiry` as it is ("keep log until expiry date").
   - What has no ABAP Cloud counterpart raises through `x_raise_on_cloud` and carries the mark `Standard ABAP only.` instead of returning silently: `bus_tr_add`, `lock_read`, `lock_delete_entries`, `job_submit_report`. `tr_is_released` reads status `N` as released, `lock_get_owner` compares parameter names in upper case, `gos_attach` deletes the stored document again when the link fails, `mail_send` passes the file name of an attachment in its header (`&SO_FILENAME=`).
   - Deliberately left as they are: `c_join` and `regex_replace_all` read a c field without its trailing blanks (padding - pass a string); `sql_like` gives no condition for a pattern without `*` or `+` (recorded by its test); `numrange_get_next` keeps its parameter names (a rename is a signature change); `tr_get_user_requests` lists tasks on Standard ABAP (`type` tells them apart, and `bus_tr_add` records on a task); `xml_stringify` keeps `cx_xslt_serialization_error` in its RAISING clause; `url_escape` stays beside `url_encode`; `lock_is_locked` keeps its probe (the same owner's second lock only counts up, as far as known - not verified on a system); `hash_calculate` hashes characters (not verified against another system).

   **Decided in the second 2026-12 round (six passes: classic exceptions, swallowed errors, the classes beside the context class, edge inputs run in Node, call examples). Same rule - a consumer copy with the old behaviour is outdated:**
   - A call of an SAP method with CLASSIC exceptions is never functional where the name or the type comes from data: `get_method_parameter_type` goes through `sys_method_param` (raises `CLASS=>METHOD has no parameter X`), `get_ddic_field_list` is asked only of a DDIC type (`is_ddic_type( )`) and with EXCEPTIONS, `get_component_type` with EXCEPTIONS, a type by `rtti_describe_by_name`. A function module that may send a MESSAGE is called with `error_message` (the F4IF modules of `search_help_select`, DOCU_GET). The fixed names every system has (`T100` in `check_abap_cloud`, `DFIES`, `ABAP_BOOL`) stay functional.
   - `jwt_decode`: an `exp` that is there and is no number means expired; 0 and negative numbers are compared as they are. No `exp` and a payload that is no JSON stay "not expired".
   - Range rows are read in any case and an initial option is EQ - in `filter_get_sql_where`, `range_check` and the token list alike; an unknown option is still left out. `sql_like` keeps blanks inside the pattern. `filter_get_multi_by_sql_where` and `filter_get_sql_by_sql_string` read a statement over several lines, and raise for `IN ( )` and for empty parentheses.
   - A field that is a table, a reference or a deep structure raises in `itab_count_by`, `itab_distinct`, `itab_sum_by`, `itab_group_sum_by`, `data_set_by_path` and for the lines of `itab_get_csv_by_itab`; `itab_sort_by` leaves the table as it is. `data_diff` raises unless old and new are structures and compares components with `data_equals`. `bus_tr_add` and `bus_search_help_read` raise for a reference that is no standard table; `bus_search_help_read` is `Standard ABAP only.`.
   - Calendar: December 9999 has a last day, `cal_add_months` answers an initial date outside the years 0001 to 9999, `cal_add_workdays` raises when the count leaves the calendar.
   - `conv_string_to_date` reads one-letter formats (`D.M.YYYY`) and answers initial for a format without a four-digit year, a month and a day (no century rule for `YY`); `conv_string_to_time` reads `p.m.`; `conv_number_to_string_short` writes a dot for an initial separator; `conv_get_text_by_user` gives an empty text for blanks and an oversized number as it is.
   - `check_is_email` refuses a second `@` and a line break. `url_param_get_tab` reads a text without `?` as a URL without parameters when a slash stands in front of its first `=` or `&`; `url_get_authority` takes only a real scheme in front of `://`. `random_int` covers ranges of 2^23 values and more (two generator steps).
   - XLSX: `add_sheet` checks `print_area` and the length of the sheet password (15) at once, `start_cell` is exactly one cell, a backslash in a number format escapes the next character, a sheet name does not start or end with an apostrophe, a quote in a shared formula is closed only by the character that opened it. HTTP client: a query is appended with an ampersand to a path that holds one. AI: the content blocks of an answer are read by index (the members of a JSON array come sorted as text).
   - Open, each needing a system or a decision: `bapi_finish`, `tr_check_status` and `form_get_pdf` call their modules without `error_message` or `OTHERS`; `tr_import` repeats without a pause when ENQUE_SLEEP fails; Standard ABAP swallows a failed transport read where ABAP Cloud raises (documented); `job_get_status` on ABAP Cloud cannot tell "no such job" from a failed call; `regex_match` passes a c field with its trailing blanks; `hash_hmac` with an empty key and `c_split` with an empty separator are only known from the transpiled runtime; an XLSX cell text beyond 32767 characters is written whole.

   **Decided in the third 2026-12 round (a comparison with two other utility libraries; written new in this catalog's style, nothing copied):**
   - New: `range_get_by_text`, `c_extract_between` / `c_extract_all_between`, `c_split_pairs`, `c_get_words`, `c_to_title_case`, `text_template_render` (`{name}`, raises for a missing name unless `partial`), `conv_get_xstring_by_hex` / `conv_get_hex_by_xstring`, `hash_equals` (compares every byte), `hash_crc32`, `gzip_stream_compress` / `gzip_stream_decompress` (RFC 1952 around the deflate stream, CRC and length checked), `uuid_get_x16` and the x16 conversions, `cal_is_leap_year`, the quarter and year borders, `cal_add_years`, `time_get_stampl_by_iso` (RFC 3339 - a zone is required), `time_get_stamp_by_unix`, `time_get_utc_offset`, `http_header_bearer` / `http_header_basic`, `csv_read_into` (typed columns by header name or position; a value that does not fit raises), `xml_get_values_by_path`, `regex_split`, `regex_replace_first`, `regex_escape`, `regex_get_groups`, `data_diff_to_control`, `currency_round`.
   - Widened, every parameter optional: `cal_add_months` / `cal_add_years` take `ultimo` (the last day of a month stays the last day); `data_diff` takes `t_ignore` and `deep` (components of a substructure as `A-B`); `numrange_get` / `numrange_get_next` take `ignore_buffer`; `json_stringify` / `json_parse` take `name_case` (`CAMEL` or `PASCAL`); `filter_get_sql_where` and the range class's `get_sql` take `with_null` (EQ an empty value also matches NULL); `get_sql_multi` takes `operator` (`OR`).
   - `cal_is_workday` (and with it `cal_add_workdays` / `cal_count_workdays`) reads a factory calendar now: CL_FHC_CALENDAR_RUNTIME where it exists, DATE_CHECK_WORKINGDAY otherwise - not yet verified on a system. The transpiled runtime has only a stub of the calendar runtime that aborts, so the tests do not call it.
   - The range class's `get_sql` writes a number through a string template (`'-5'`, never `'5-'`) and raises for CP / NP on a field that is not character-like.
   - `regex_get_groups` bounds its loop by the brackets of the pattern: the transpiled runtime answers an empty text behind the last group instead of raising CX_SY_INVALID_SUBMATCH.
   - Deliberately not taken: UTCLONG methods (no such type on 7.02); interfaces and mock objects around the helpers (the catalog is static methods by design); an explicit client condition (Open SQL adds it); CSRF handling and a replaceable transport in the HTTP client; a compression level and file time for ZIP (the signature of CL_ABAP_ZIP differs by release); a full XML tree (`xml_get_values_by_path` and the reader cover it); constants of named regex patterns; the last number of a number range on ABAP Cloud; a daylight saving flag (`time_get_utc_offset` answers the offset); day borders (`time_stampl_from_tz` covers them); labels and a header switch for the CSV writer.

   **Decided in the 2026-12 review of abap2UI5's copy (five findings in `z2ui5_cl_ui5_util_context`, changed here first). A consumer copy with the old behaviour is outdated:**
   - `rtti_get_classes_impl_intf` has no `read_description` any more, and `rtti_get_class_descr_on_cloud` went with it: no consumer set the parameter (checked: abap2UI5, ui-toolkit, app-basis-tools, mcp-app-endpoint, app-admin-cockpit, business-api), so the description read was a hundred lines nobody ran. `ty_s_class_descr` keeps its `description`, unfilled: app-admin-cockpit calls the method dynamically and declares the row itself.
   - The lookup raises `zabaputil_cx_util_util_error` on Standard ABAP as it does on ABAP Cloud, with the same text: a failed `SEO_INTERFACE_IMPLEM_GET_ALL` (`sy-subrc`, or a runtime without the function module) is no longer an empty list, which a caller read as "no class implements it". `NOT_EXISTING` - an interface the repository does not know - stays an empty list. `rtti_get_class_impl_intf` and `rtti_create_by_intf` raise with it. The callers that were read catch it (abap2UI5's exit and monitor lookup, mcp-app-endpoint, app-admin-cockpit); ui-toolkit's `z2ui5_cl_utk_layo_auth` and app-basis-tools' `z2ui5_cl_asc_auth` were not read - they meet the same exception on ABAP Cloud already. The `sy-subrc` branch has not run on a system.
   - Includes are resolved in one place, the included view (`cl_abap_structdescr->get_included_view`): `rtti_get_t_attri_by_include` reads it, `rtti_get_t_attri_by_any` and `rtti_get_t_attri_by_table_name` ask there. The walk over `get_components( )` is gone - `expand_components` and the `depth` of `rtti_get_t_attri_by_include` had no caller outside the context copies and their tests. Both gave the same rows for a plain include, an include of an include and an include with a suffix (the test ran against both). They differ in the transpiled runtime for an include with a name inside an include with a suffix, which that runtime describes wrongly either way (the walk listed the inner field twice, the view lists the inner name as a field) - not in the tests, and not checked on a system.
   - `cl_abap_typedescr=>describe_by_data_ref` is called in one method, the protected `rtti_describe_by_data_ref` (unbound for a reference that is not bound). A method that describes a reference asks there and decides what an unbound answer means; it does not write the call with `EXCEPTIONS` again.
   - `rtti_get_flat_components` answers for a table of any kind - the row type is all it reads. The answer does not say the table kind: a caller that types a field symbol for a standard table asks `rtti_check_table_standard` (abap2UI5's `attri_json_fast` asked through a line of the table until its copy has this).
   - `msg_get_t` gives no row for a table whose row type has no message component (`msg_check_struct`, asked once per table): the rows used to be mapped one by one into entries with nothing in them. A single structure keeps its documented row without a text, and a row type with one component named like a message part (`TYPE`) is mapped as before. `msg_map_target` is the one list of the component names; `msg_map` sets by it.

   **Synced back from abap2UI5's copy (2026-12, three findings of a bug review there). A consumer copy with the old behaviour is outdated:**
   - `rtti_check_printable` answers true for an xstring as it does for a fixed-length x: both render as their hex digits. An xstring handed to the exception class as its text was `UNKNOWN_ERROR`.
   - `msg_get_by_oref_attri` skips a public attribute that is initial: an exception class with an attribute `TEXT` or `TYPE` it does not fill lost its `get_text( )` and its severity to that empty value. A filled attribute still wins over the exception's own text.
   - `rtti_check_same_type` is new: whether the data objects behind two references have the same type (`applies_to_data_ref`), false for an unbound reference. abap2UI5 asks it before it compares a bound value with its snapshot, where the app may have created the reference anew with another type.

   **Extract methods with their pragmas.** A naive `METHOD <name>.` extractor silently skips `METHOD constructor ##ADT_SUPPRESS_GENERATION.` and every other declaration carrying a pragma or a pseudo-comment — the method then appears in neither the missing list nor the changed list, and a defect in it survives every sync run that has ever been made. The 2026-09 sync found two real changes hiding in exactly that method. Match the pragmas, and sanity-check the extracted method count against `grep -c '^  METHOD'` on both sides.
5. **Multi-environment compatibility is non-negotiable:** every method must work on NW 7.02, Standard ABAP, and ABAP Cloud, because any consumer may run on any of these targets. Environment-specific behavior is branched via `check_abap_cloud( )` and dynamic calls so the code compiles everywhere.

**Why the consumers need this at all:** in every consumer, *all* system- and environment-specific functionality is reached through a method of its context class — never by calling `cl_abap_*`, a function module, or an environment-specific API directly. That is what confines the dependency on SAP standard objects to one class per project and makes those projects portable across all three targets and transpilable to JS. This catalog exists to keep that one class from having to be written from scratch in every project.

## Naming: one prefix swap renames everything

Every object of this catalog is `zabaputil_<type>_util_<area>[_<name>]` - `util` is the catalog's segment, the area says what it is:

| Area | Objects | Package |
| --- | --- | --- |
| `util` | `zabaputil_cl_util_util_context`, `_http`, `_ai`, `_db`, `_log`, `_msg`, `_range`, `_xml`, `_xlsx`, `zabaputil_cx_util_util_error` | `src/` |
| `ajs` | ajson: `zabaputil_cl_util_ajs`, `zabaputil_if_util_ajs_types`, `zabaputil_cx_util_ajs_error`, ... | `src/00/01/` |
| `srt` | S-RTTI: `zabaputil_cl_util_srt_type`, `_data`, `_struct`, ..., `zabaputil_cx_util_srt` | `src/00/02/` |

**A copy is renamed by swapping the prefix `zabaputil_<type>_util_` for the consumer's `<prefix>_<type>_<segment>_`** - nothing else, no table: `zabaputil_cl_util_util_context` becomes `z2ui5_cl_ui5_util_context` in abap2UI5 (segment `ui5`), `z2ui5_cl_utk_util_context` in ui-toolkit (`utk`), `zabaputil_cl_util_ajs` becomes `z2ui5_cl_ui5_ajs`, `zabaputil_cl_util_srt_type` `z2ui5_cl_ui5_srt_type`. The one exception is the table `zabaputil_t_91`: a table name has 16 characters at most, so a consumer gives its copy a name of its own (`z2ui5_utk4`).

- **At most 30 characters.** The swap takes `zabaputil_cl_util_` (18) and puts `z2ui5_cl_ui5_` (13) in its place, so a copy has at most 25 - what a z2ui5 addon may use, since its own namespace rename adds up to five. The rename of this catalog itself (`npm run rename`, `build_rename`) is the same swap with the customer's prefix and no segment: `zabaputil_cl_util_util_context` becomes `zmyutil_cl_util_context`.
- **ajson and S-RTTI are taken from here, never from the mirrors.** The mirrors keep their own names (`zabaputil_cl_ajson`, `zabaputil_cl_srt_typedescr`); `.github/vendor-mirror.json` is the one table that turns them into catalog names (`vendor-mirror.mjs`, see the rules). A consumer copies them out of `src/00/01` and `src/00/02` like every other class and leaves out what it does not need. Both are the MIT-licensed work of others ([ajson](https://github.com/sbcgua/ajson), [S-RTTI](https://github.com/sandraros/S-RTTI)): their copyright notices and licences are in `LICENSES-THIRD-PARTY.txt`, and a consumer that copies the classes carries the same notices in a file of that name.
- **One segment per project**, so that copies of different projects with the same prefix never meet in one system: `util` this catalog, `ui5` abap2UI5, `utk` ui-toolkit (and the addons built on it), `bus` business-api. A new consumer takes a segment that is not in this list and adds it here.
- Until 2026-11 the names were `zabaputil_cl_util_context`, `zabaputil_cl_ajson`, `zabaputil_cl_srt_typedescr`, `zabaputil_cl_pdf` - a manifest or a note under those names describes the same objects.

## Repository Structure

```
src/
├── zabaputil_cl_util_util_context.clas.abap  # THE master utility façade (strings, JSON, XML, RTTI,
│                                             #   UUID, calendar, locks, BAL, transports, ...)
├── zabaputil_cl_util_util_http.clas.abap     # Unified HTTP abstraction (on-premise + cloud)
├── zabaputil_cl_util_util_ai.clas.abap       # Language models: Claude, OpenAI-compatible, ABAP AI SDK (ISLM)
├── zabaputil_cl_util_util_db.clas.abap       # Key/value persistence (table zabaputil_t_91)
├── zabaputil_cl_util_util_log.clas.abap      # Logging
├── zabaputil_cl_util_util_msg.clas.abap      # Message handling
├── zabaputil_cl_util_util_range.clas.abap    # Select-option range builders
├── zabaputil_cl_util_util_xml.clas.abap      # Fluent XML builder
├── zabaputil_cl_util_util_xlsx.clas.abap     # XLSX workbooks: internal tables to sheets and back
├── zabaputil_cx_util_util_error.clas.abap    # THE exception (no-check): text chain, full diagnostic report
├── 00/
│   ├── 01/                                   # ajson — DO NOT MODIFY (copied from abap-util/mirror-ajson)
│   └── 02/                                   # S-RTTI — DO NOT MODIFY (copied from abap-util/mirror-srtti)
```

Every class has a `.testclasses.abap` file. The master carries the **full** test suite — every method, all three targets — and is the only place where a vendored method is guaranteed to be covered. Consumers may additionally test their own copy (abap2UI5 does, for the subset it vendors); that does not replace the coverage here, and a method synced back from a consumer needs its tests written in this repository.

## API.md and the API page

[API.md](API.md) lists every public method with one line on what it does and its parameters with their types,
and the public types of every class. It is **generated** -
`npm run api` writes it from the ABAP Doc of the classes (`.github/scripts/api-doc.mjs`), the workflow `api` fails
while it is not current and publishes the same content as a page to GitHub Pages on every push to `main`.

The context class has more than 20,000 lines: to find a method, or to see whether one exists before writing it,
read `API.md` (one line per method, with the types of its parameters), then the class.

- **Every public method has ABAP Doc**, and its first sentence says what the method does - that
  sentence is the row. Behind it the comment says what a caller cannot see in the signature, because a
  model reads nothing else before it writes the call:
  - **when the method raises and when it answers empty** - `Raises for ...`, `Never raises: ... is empty when ...`;
  - **a side effect** - a COMMIT WORK, an authorization check, a lock, a limit;
  - **an `@parameter` line for every parameter a caller can get wrong**: what a generic parameter (`any`, `data`,
    `clike`) expects, what a flag or a default does, the format or the fixed values, what comes back when
    nothing is found. Lower case, no period, one line (`"! @parameter name | text`). A text that only repeats
    the first sentence is left out.
  Write what the code does, not what the method is meant to do: the texts were checked against the
  implementations (2026-12), and a sentence that contradicts the code is a defect of the comment.
- **The page carries the rest** (`npm run api:html` writes it to `_site/`, the workflow publishes it):
  `api-full.md` and one file per topic under `api/` - every method with its whole ABAP Doc, the text of each
  `@parameter` and a call -, `api.json`, the same as data, and `llms.txt`, the index of all of it with the
  rules for a model (`rules` in `.github/api-doc.json`).
- **The call of a method is taken from its unit tests** - nobody writes examples. The generator picks, per
  method, a call of the test classes: not one a test expects to raise, the one without local variables first,
  the one whose result the test compares with a literal first (`assert_equals( exp = ... act = <call> )`), and
  shows that result behind it. So a test written as `act = zabaputil_cl_util_util_context=>method( <literals> )`
  with a literal `exp` is the example of the method; a method without such a test has a call with the
  variables of the test, or none.
- **Two sentences of the ABAP Doc are marks** (`marks` in `.github/api-doc.json`): the row, the page and
  `api.json` repeat them wherever in the comment they stand, because a reader - a model above all - must not miss them.
  - `Standard ABAP only.` (or `Not on ABAP Cloud.`) - the method raises on ABAP Cloud. Every method that
    calls `x_raise_on_cloud` or raises behind `check_abap_cloud( )` says so.
  - `Not yet verified on a system.` - the method is written against the interface of the SAP objects it calls
    and has only run in the transpiled runtime, where those objects do not exist. A new wrapper of that kind gets
    the sentence; it is removed, and only then, when the method has run on an SAP system.
- A new or changed public method: write the comment, run `npm run api`, commit `API.md` with the change.
- Never edit `API.md` by hand. Texts that are not in a class - the introduction, the text of a class without
  ABAP Doc of its own, the topics the methods of the context class are sorted into by prefix - are in `.github/api-doc.json`.
- The script is the same file in abap-util/technical-api and abap-util/business-api; change it in both.
- `.github/scripts/extract.mjs` (`npm run extract -- <method> ...`) works out the closure of methods - the
  helpers they call, the types, constants and class data they name, the class constructor - and prints a class
  with exactly that, lists it (`--list`) or adds what a consumer's copy lacks of it (`--add-to <copy> [--write]`,
  the rename read from the name of the copy, new class data set in the copy's class constructor). Use it for
  step 3 of the cycle above instead of cutting methods out by hand; it reads pragmas and string templates that
  span lines. Checked by trimming the class to each topic of the API in turn and linting the result.
- The README stays short: what the repository is, how to feed the API to a language model, the
  copy-don't-depend model, the link to the API.

## PDF: abap-documents/abap-pdf

The PDF classes (`zabaputil_cl_util_pdf*`, `zabaputil_if_util_pdf_*`) were `src/01/` of this catalog until 2026-11 and are now [abap-documents/abap-pdf](https://github.com/abap-documents/abap-pdf) (abap-util/abap-pdf until 2026-12), with their names, their tests and the validation by veraPDF and Mustang. abap-pdf is a consumer of this catalog: a trimmed copy of the context class (`zabaputil_cl_util_pdf_context`) and of the exception (`zabaputil_cx_util_pdf_error`), listed in its `.github/abap-util.json`. The methods the PDF classes call stay here and keep their tests here - `zlib_compress`, `hash_calculate_raw`, `uuid_get_c32`, `barcode_gs1_build`, the RTTI helpers - and a change to one of them is taken over by abap-pdf.

## Build & Validation

```bash
npm ci
npm run lint                  # Lint, Standard ABAP (v750)
npm run lint:cloud            # Lint, ABAP Cloud
npm run rename                # Rename check: zabaputil_<type>_util_ -> znamespace_<type>_ (the longest prefix allowed), 0 issues
npm run auto_transpile        # Transpile ABAP → JS
npm run unit                  # Run unit tests in Node.js
npm test                      # all of the above
npm run downport              # rewrites src/ to 7.02 syntax - never commit the result
```

CI runs on every pull request and on every push to `main`: the lints for Standard ABAP and ABAP Cloud (`ABAP_STANDARD.yaml`, `ABAP_CLOUD.yaml`), the rename check (`test_rename.yaml`) - consumers vendor renamed copies, so every class must still lint under another prefix - and the transpiled unit tests **twice** (`test_unit.yaml`): on the source as `main` ships it and on the same source after the downport, linted at v702. `auto_downport.yaml` pushes that downport to the branch `702` on every push to `main`, `ABAP_702.yaml` lints the branch. All must stay green — they guarantee that any subset of methods can be vendored into any consumer on any release.

Every action in `.github/workflows/` is pinned to a commit sha with the tag as a comment; `bump-deps.yaml` moves the pins and the npm dependencies once a month, in one pull request.

The unit tests run on open-abap-core at the commit `node/setup/fetch-deps.mjs` pins (`npm run auto_transpile` calls it), not on its floating HEAD: an upstream change could otherwise turn `test_unit` red with no change here. A bump is a reviewed commit (`node node/setup/fetch-deps.mjs --print-latest`, then `npm test`). Since open-abap-core implements `CL_SEC_SXML_WRITER=>ENCRYPT` and `DECRYPT` (2026-12-19), `aes_cbc_round_trip` runs the AES-CBC round trip instead of returning early; open-abap-core#1406 had added `ENCRYPT` as a stub that dumps, and the pin stayed before it until then.

## XLSX: one class, the system behind the context class

`zabaputil_cl_util_util_xlsx` writes and reads `.xlsx` workbooks and names no SAP class itself: ZIP (`zip_pack`, `zip_unpack`), UTF-8 (`conv_get_xstring_by_string`), the XML reader (`xml_reader_create`, `xml_reader_next` - the sXML reader, token by token, no tree), escaping (`c_escape_xml`), RTTI (`rtti_get_t_attri_by_any`, `rtti_get_type_kind`, the `cv_typedescr_typekind_*` constants, `rtti_create_tab_by_names`) and the data element texts all come from `zabaputil_cl_util_util_context`. Keep it that way - it is what makes the class run unchanged on 7.02, Standard ABAP, ABAP Cloud and the transpiled runtime, and what a consumer copies along when it vendors the class.

- **No regex, no XSLT, no DDIC object.** Format codes, cell addresses and numbers are read character by character.
- **A table is rendered when it is added** (`add_sheet( )`, `add_table( )`), not kept as a reference to the caller's table - the table may be gone by `get_xlsx( )`. The sheet added last stays open for `set_cell( )`, `merge( )`, `set_row( )`, `add_validation( )`, ... until the next `add_sheet( )` or `get_xlsx( )`; until then its rows are kept as rendered text, one string per row of a table (`ty_s_seg`, sorted by row and column), never as an object per cell.
- **Styles go through one registry** (`style_get`): a combination of number format, font, fill, border and alignment is one `xf`, equal combinations share it, and fonts, fills and borders are listed once each.
- **A formula is written without a value, or with one worked out here** (the totals row adds up while the rows are written): `get_xlsx( )` then asks Excel to recalculate on load (`calcPr fullCalcOnLoad`). A totals formula is `SUBTOTAL( )` - over the column of the Excel table by name, over the cells where the sheet has no table.
- **Reading goes row by row** (`sheet_read_row`) and never builds the whole sheet in memory for `get_table( )`.
- **`xml_reader_create` sets no option on the sXML reader**: as it comes it reports a text of blanks only where it is all an element holds and leaves out the indentation between elements, and the transpiled runtime implements no `set_option`.
- **The reading tests are slow in the transpiled runtime by its XML parser** (it searches the document from the start for every token) - keep the workbooks of the tests small; a system parses in the kernel.
- `zabaputil_cl_util_util_context=>conv_get_xlsx_by_itab` stays as the one-sheet writer of a trimmed context copy (`zabaputil_cl_util_util_log` writes its log with it). `conv_get_itab_by_xlsx` is deprecated and stays a stub that raises, because the context class cannot call the class that calls it - decided in 2026-11: no consumer calls it (checked: abap2UI5, abap-cloud-gui, table-content-loader), removing it would only turn a runtime error into an activation error for an unknown caller. Read a workbook with the XLSX class.
- **The parts of a workbook that was read are unpacked when they are read** (`zip_load`, `zip_get` of the context class), not all at once: a sheet that is not read is never unpacked.

## One class per purpose

There is exactly one HTTP class (`zabaputil_cl_util_util_http`) and one exception class (`zabaputil_cx_util_util_error`). Until 2026-11 each had a twin (`zabaputil_cl_http`, a subset; `zabaputil_cx_error`, the superset with the chain rendering and the full report) and the consumers copied different ones. They were merged under the `util_` names with the superset's code. Do not add a second class for a purpose that has one - widen the one that is there.

## Checking a consumer's copies: `sync-check`

```bash
node .github/scripts/sync-check.mjs --consumer ../ui-toolkit            # exit 1 on a finding
node .github/scripts/sync-check.mjs --consumer ../ui-toolkit --report   # list only
```

A consumer describes its copies in `.github/abap-util.json`: the master commit they were taken from, the rename (copy name → master name) and, per copy, the master file, whether it is trimmed, and the differences that are decided (`settled`) or have no master (`own`), each with its reason. The method list is not written down - it is read from the copy. The script compares bodies and declarations after the rename, without comments and layout, and extracts methods with their pragmas (the two traps described above). It reports `changed`, `copy-only` (sync it back) and, for a copy that is not trimmed, `missing`.

Run it at the manifest's commit to see what the consumer changed since the copy was taken, and at `main` to see what a refresh would bring. It is the first step of every sync run; the decision what to merge stays with the reader.

ajson and S-RTTI are not in `abap-util.json`: a consumer lists them in `.github/vendor-mirror.json`, and its own `vendor-mirror.mjs` writes the copy from `src/00/01` and `src/00/02` here. `node .github/scripts/mirror-check.mjs --consumer <dir>` compares that copy with this checkout - it rebuilds what the consumer's script would write (same rename, same handling of `tests`) and runs none of the consumer's code. It fails on a file that differs, is missing or is gone here, and on an object here that the manifest neither names nor drops.

The consumers with a manifest - each sync run goes through all of them:

| Consumer | Copies | Check in its CI (copies against the manifest's commit) |
| --- | --- | --- |
| abap2UI5 | context class (trimmed), HTTP, exception; ajson and S-RTTI (`vendor-mirror.json`) | yes (`ci`, job `sync`) |
| ui-toolkit | context class (trimmed), XLSX, DB, HTTP, AI, exception; ajson and S-RTTI - for itself and for the addons built on it (abap-cloud-gui, app-sql-console, app-basis-tools), which keep no copies of their own | yes (`ci`, job `sync`) |
| abap-pdf | context class (trimmed), exception - for the PDF classes, which app-pdf-forms names directly | yes (`sync`) |
| lock-manager | context class (trimmed), exception | yes (`ci`, job `sync`) |
| mcp-app-endpoint (formerly abap-agent-runtime) | ajson only (`vendor-mirror.json`) | - |

**Both directions are checked.** A consumer's own CI compares its copies with the master commit its manifest names: a fix or a method made in a copy and not synced back here fails it. The workflow `consumers.yaml` here compares every consumer's copies with `main` once a week (and by hand), with `sync-check` for what `abap-util.json` lists and `mirror-check` for what `vendor-mirror.json` lists: a consumer whose copies are behind fails it - refresh them from `main` and move the manifest's `commit`, or run the consumer's `vendor-mirror.mjs` for ajson and S-RTTI. A consumer added to the table is added to its matrix too.

The repositories `legacy-*` (layout-management, popups, range-filter, se16n, table-content-loader, table-maintenance) are no longer maintained: their manifests stay as they are, nobody syncs from or to them, and a sync run skips them. Their successor is ui-toolkit.

A consumer that vendors a class of this catalog without a manifest is compared by hand until it gets one; add it to the table when it does.

business-api is no consumer of this kind: it keeps no copies, calls `zabaputil_cl_util_util_context`, `_db` and `zabaputil_cx_util_util_error` directly and needs this repository installed first (its AGENTS.md, "technical-api"). There is nothing of it to compare, so it is in neither the table nor `consumers.yaml`.

## Rules for AI Assistants

1. **Do not modify `src/00/01/` (ajson) and `src/00/02/` (S-RTTI)** — copied by `vendor-mirror.yaml` from this organization's mirror repositories ([mirror-ajson](https://github.com/abap-util/mirror-ajson), [mirror-srtti](https://github.com/abap-util/mirror-srtti)), which rename the upstream projects to `zabaputil_` and apply their local patches; `.github/scripts/vendor-mirror.mjs` gives every object its catalog name from the table `.github/vendor-mirror.json` (`--check` compares without writing). A change belongs in the mirror (upstream, or its `.github/scripts/patch.mjs`), a new upstream object in the table. Consumers take ajson and S-RTTI from here, not from the mirrors.
2. **Never break the master-catalog contract** (see above): this repository must remain the superset of all utility methods across all consumers — for *every* vendored class, not only the context class. Methods added downstream are merged back here by the periodic AI sync, and unit tests live here.
3. **Always run `npx abaplint`** before considering changes complete.
4. **Multi-environment compatibility** — code must work on NW 7.02, Standard ABAP, and ABAP Cloud. No direct use of on-premise-only or cloud-only APIs without a dynamic-call branch.
5. **String literals use backticks** (`` ` ``), not single quotes; `xsdbool()` for booleans; `NEW #()` instead of `CREATE OBJECT`.
6. **Public API stability:** downstream copies mirror method signatures, so default to additive changes — new methods and new optional parameters, not edits to what exists.

   A rename is possible, because nobody installs this repository as a dependency (every consumer runs its own renamed copy, so a rename here breaks no running system). But it only pays off if it lands everywhere at once: rename in this catalog **and** in every consumer's context class in the same coordinated change, or the next sync reports the signature as drift and reverts it. Before renaming, check each consumer for callers that pass the parameter **by name** — a consumer that cannot be edited blocks the rename outright. Concrete case: `rtti_create_sel_tab_type`'s `ir_tab` keeps its Hungarian name because abap2UI5's frozen `src/99` passes it as a named argument; the parameter is documented as such at the declaration in both repositories.
