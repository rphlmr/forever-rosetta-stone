# Catalog import and resync

[Back to the project](../README.md) · [Database](database.md) · [Source adapters](../datasources/SOURCES.md)

This is the reference for import/update/resync decisions. Apply it **per entity ID, field
and target language**. Source collection, catalog changes, translation authoring and runtime
rendering are separate operations. Refreshing sources never edits catalogs.

## Source priority and provenance

**Blizzard, Wago, Questie and EG Link are trusted providers**, within their supported fields.
Trusted does not mean every row is applicable: verify Forever identity, locale, field,
English context, placeholders, input hashes and source flags first.

1. Compare declared game builds where available. A newer Blizzard build takes precedence;
   an older Blizzard snapshot cannot replace newer Wago/Questie/EG text. Unknown builds
   do not establish freshness. Git revisions and collection dates are pins, not game builds.
2. Among applicable candidates, prefer real localized native text, then localized community
   text, before English fallback. EG server hotfixes take precedence over matching client
   text at a comparable build. Unresolved competing wording stays in review.
3. Preserve a real existing localized source instead of replacing it with English fallback.
   Imported older core text may yield to a demonstrably newer core source; explicit manual
   corrections remain protected and require review.

Keep source wording and its real provenance. Questie `community` text remains `community`;
never relabel it `original`, rewrite it to agree with another language, or label a copied
English value as a native target translation. Source text may legitimately equal English.
That equality is accepted source wording, but does not prove a non-English translation
for authorizing a new AI job.

Provider ownership is detailed in [the source map](../datasources/SOURCES.md): Blizzard
supplies quest titles/descriptions; Questie supplies summaries and missing titles; EG supplies
NPC/item text, not quests. Wago supplies client-table text and structured dependencies.

## Book identities and existing source text

The [book codex pipeline](../datasources/books/README.md) reconciles Vanilla identities from
VMaNGOS with Forever item identities from Wago and observed object identities from EG Link.
Identity-only runs stay under ignored imports. Explicit `--book-texts` collection adds existing
book wording with source snapshots and field provenance; `resync.py prepare-books` prepares
new book/page records for the same immutable apply/verify boundary. VMaNGOS text retains
community origin and Vanilla-reference scope, never automatic native-Forever authorship.
Normal refreshes skip the book sources and catalogs. Use the dedicated book refresh to collect,
review and apply source text with provenance. Preserve accepted manual and non-AI text.
Applicable native or community sources replace AI text when the English context matches.
Missing, placeholder or ambiguous prose and changed English stay absent or in review.

For `books.name` and `bookpages.description`, missing official and community targets may both
be translated with AI from matching English present in the verified book corpus when no applicable
localized source is available. Prefer exact reuse first. Apply and verify source additions before
queueing authorship. This exception applies only to book/letter fields in the dedicated pipeline.

## Target languages

Official Forever locales are `enUS`, `deDE`, `esES`, `esMX`, `frFR`, `koKR`, `ptBR`, `ruRU`,
`zhCN` and `zhTW`. Additional locales are `csCZ`, `daDK`, `hrHR`, `itIT`, `ltLT`, `plPL`, `roRO`, `svSE`,
`thTH`, `trTR` and `ukUA`; Italian belongs to this additional group for Forever. Code owns these
sets in [`official_text.py`](../tools/catalogs/official_text.py); configured targets live in
[`catalogs/quests/metadata.json`](../catalogs/quests/metadata.json).
Quest text and NPC dialogue have [specific exceptions](#quest-text-and-captured-objectives).

| Situation | Official target languages | Additional target languages |
| --- | --- | --- |
| Applicable localized source exists | Use its exact text and provenance | Use its exact text and provenance |
| No localized source exists | Preserve an applicable translation or use canonical English with its real provenance | Preserve the existing accepted translation |
| New authored text is needed | A verified official source can support a provisional translation | Apply the same source evidence rule |
| Eligibility evidence is missing | Use source text; report unresolved source gaps | Keep existing translations; block new AI jobs |

Provisional AI translations yield to applicable localized source text and are retained while
the only alternative is an English fallback. Existing translations are **not retroactively removed**
because a new-job eligibility check fails. A changed English meaning requires review.
On a later resync, applicable non-AI source wording for the same locale and field replaces
an AI translation when its English context and placeholders match.
When English itself retains AI authorship, copying it must retain that provenance honestly.
Never invent English, labels or objective bindings to fill missing source data.

## Eligibility for provisional AI translations

For the same ID and field, require at least one verified source in an official client
language from the newest applicable game build in the available evidence. English alone is
sufficient when the source is native, nonempty and matches the maintained English field.
Non-English evidence must be applicable to the current English context. Compare builds
numerically. A Git revision, timestamp or collection date does not outrank a game build.
Prefer verified server hotfix evidence when it differs from the same-build export.
Hold conflicts that remain unresolved. Exclude flagged and AI-authored source evidence.
Use an applicable localized source before authoring for that locale. The verified quest
fields below have their own evidence rules.

For `quests.summary`, a verified Blizzard Forever quest response can instead confirm the
quest ID. The composed QuestieDB snapshot must provide an unflagged, unambiguous English
summary for that ID at a pinned revision, and its wording must match the maintained English
summary. Blizzard confirms the quest identity. QuestieDB remains the source of the summary.
This exception applies only to quest summaries, including when the Blizzard
web API exposes only the full description.

The upstream-source path determines eligibility from the verified corpus.

[`import_policy.py`](../tools/catalogs/import_policy.py) shares this check between ordinary,
foreign and fallback queues, batch validation and label tooling. The template pilot uses the
same rule with an explicitly supplied verified corpus, rather than a saved queue decision.
Without a corpus it cannot classify missing additional text as an authorized policy absence.
Existing rendered translations are tested regardless of new-job eligibility.

Item-set eligibility uses the owned item-set ID and matching English set name, backed by
hash-verified Wago `ItemSet` locale exports. GlobalStrings import and queues use the
owned tooltip-key maintenance scope. Unused labels are not coverage backfills; production
builds still ship every owned GlobalString for dynamic native tooltip lookup.

## Quest text and captured objectives

An existing English quest summary with original or community
English provenance may be translated directly from the maintained catalog. Use the recorded
build, index and type of an original English `wowClient` objective, or a verified binding in
`clientObjectiveBindings`. Bindings record the observed client build, locale, index and type
along with the hash of the verified English field. Verify the English wording against the
observed objective or an independently identified target for that same row before recording
the binding. An event label can also use a unique captured English event objective with the
same wording on the same quest. Keep the captured index, type and placeholders when translating
indexed objectives.
These rules apply to missing translations in all supported target locales.

Verified English wording owned by a quest or NPC dialogue entry is sufficient for
provisional AI translations in any supported target locale. This exception covers only
`dialogue.<key>` fields on quests and NPCs. Use the English text and its recorded context,
preserve formatting tokens, and mark authored fields as `ai` from `enUS`. A later applicable
source for the same dialogue identity and locale replaces its AI wording during resync.
Existing non-AI translations retain their normal source priorities.

Questie English source snapshots with community authorship are valid English context when
no native English snapshot exists. Verified snapshots take precedence over catalog claims;
conflicting English candidates and AI English do not create fallback pairs.

Questie paragraph arrays with explicit empty separators retain their newline structure.
Multiple nonempty entries without paragraph separators remain ambiguous objective lists;
they are not joined or promoted to indexed client objectives.

**Preserve accepted additional-language translations of captured quest objectives**, including
their indices, types and placeholders. Missing upstream localized objective text does not
authorize removing them or retranslating them from scratch. Relationships alone never establish
client indices; progress, completion and reward values remain live client data.

## One update pipeline

Run commands from the repository root. Use a new ignored output directory for every run.
`PREVIOUS` means the corpus of the last successfully applied update, not the last download.
On a fresh checkout with no retained corpus, omit `--previous`: preparation checks the fresh
source fields against the maintained catalogs. No old download or prepared result is required.

1. Refresh the required providers, then build and verify SQLite. The refresh orchestrator
   performs these stages; see [refresh options](../datasources/README.md) for credentials,
   pins and verified reuse of unselected providers. Keep reused runs on disk.
2. Prepare affected IDs/fields against the previous corpus. Review source conflicts,
   new-entity candidates, changed text/provenance and unresolved fields before application.
   New entities remain candidates; they are not silently created by resync.
3. Apply and verify immutable prepared results through `resync.py`. Do not repair imported
   translations with manual catalog edits or agent-authored replacements.
4. Create jobs only for affected remaining gaps. Reuse accepted source wording before any
   eligible AI authoring. This stage does not call a model or translate existing text again.
5. After accepted catalog changes, check formatting, build once and run relevant tests and
   matrices. Install only the validated generated packs and intended runtime files.

After accepted catalog updates, check the
[versioned tooltip regression corpus](../tests/fixtures/tooltip-regressions/README.md).
Its source hashes identify stale selected scenarios. Prepare a new ignored proposal, review
the independent expected-text diff, replay it against the rebuilt database, then explicitly
apply the fixture update. Unrelated catalog changes do not require regenerating the corpus;
raw provider downloads never rewrite expectations or historical client captures.

```sh
uv run --no-project --with lupa==2.8 python datasources/refresh.py \
  --output datasources/imports/NEXT

uv run --no-project --with lupa==2.8 python tools/catalogs/resync.py prepare \
  --database datasources/imports/NEXT/corpus.sqlite \
  --previous datasources/imports/PREVIOUS/corpus.sqlite \
  --output datasources/imports/UPDATE

# Review UPDATE/manifest.json, changes.json, held-source-conflicts.json,
# new-entity-candidates.json and unresolved.json before applying.
python3 tools/catalogs/resync.py apply --directory datasources/imports/UPDATE
python3 tools/catalogs/resync.py verify --directory datasources/imports/UPDATE
uv run --no-project --with lupa==2.8 python tools/catalogs/resync.py queue \
  --directory datasources/imports/UPDATE

python3 tools/catalogs/format-catalogs.py --check
uv run --no-project --with lupa==2.8 python tools/build/build-lua-database.py
uv run --no-project --with lupa==2.8 python tests/run-tests.py --unit-only
uv run --no-project --with lupa==2.8 python tests/python/test-template-pilot.py
```

The pilot covers selected entries, not the full catalogs. Use the relevant strict matrices
for the affected scope; see [validation](development.md#strict-id-only-coverage).
With `test-template-pilot.py --database datasources/imports/NEXT/corpus.sqlite`, missing
additional targets can be classified using the shared policy and verified source evidence.

Ordinary updates are incremental. Unchanged sources do not trigger a historical reset or
retranslation of all languages. One-time migrations are not maintained commands: any temporary
preparation script stays ignored, uses the normal apply/verify boundary, and is removed after
validation. Keep reports, queues, raw inputs and SQLite under `datasources/imports/`.

## Equipment enchantments and temporary modifiers

Refresh `SpellItemEnchantment` whenever the pinned Forever build changes. The dedicated
preparation step checks the complete official-locale export and updates the names and
durations together, including newly added IDs. It also works with a full Wago refresh.

```sh
python3 datasources/refresh.py --sources wago --wago-tables SpellItemEnchantment \
  --wago-locales enUS deDE esES esMX frFR koKR ptBR ruRU zhCN zhTW \
  --output datasources/imports/ENCHANT_SOURCES
python3 tools/catalogs/resync.py prepare-item-enchantments \
  --database datasources/imports/ENCHANT_SOURCES/corpus.sqlite \
  --output datasources/imports/ENCHANT_UPDATE
python3 tools/catalogs/resync.py apply --directory datasources/imports/ENCHANT_UPDATE
python3 tools/catalogs/resync.py verify --directory datasources/imports/ENCHANT_UPDATE
```

Review the prepared manifest and `changed-english.json` before applying. Use the
prepared scope for the standard translation queue and batch validator. The eight
additional targets require the usual verified official translation evidence.
Accepted wording and named variants stay with their enchantment ID.

```sh
uv run --no-project --with lupa==2.8 python tools/catalogs/translation-work.py \
  --database datasources/imports/ENCHANT_SOURCES/corpus.sqlite queue \
  --scope datasources/imports/ENCHANT_UPDATE/translation-scope.json \
  --output datasources/imports/ENCHANT_UPDATE/translation-queue.json
```

Compile accepted translations through the normal build. The permanent prefix and
the four temporary duration formats use the existing GlobalStrings workflow.

## Integrity and prepared decisions

Source/input hashes establish which evidence was used. Result hashes detect changed prepared
files; optimistic catalog hashes detect concurrent edits. Application preflights every file
before its first write. Conflicting sources stay in review, and unresolved source fields block
application. Verification checks the applied bytes against the prepared results.

A field found only upstream, absent from both maintained English and the official target,
does not require a fallback or block application. Existing official AI text without an
owned English source still requires review; preparation never invents its replacement.

Internal import decisions have no policy-version counter or compatibility/migration layer.
Prepare a new run with the current tools before applying it; after changing import rules,
discard the old preparation and prepare again. Reports and proposals under ignored imports
are disposable working files, not supported inputs to replay across tool changes.
Database-format and public API versions are separate and unchanged. The pilot uses the
shared rule directly and does not depend on a versioned queue.

## Cache lifecycle

Do not clear every cache before every update. Each refresh uses a new run directory and
verifies source hashes; explicit reuse retains pinned inputs and their original paths.
Blizzard conditional requests can reuse unchanged responses. Missing or changed input files
must fail validation or be fetched again, never silently accepted.
Blizzard GET transport timeouts/disconnects have at most three attempts, all paced by the
same request limiter. HTTP refusals and validation errors still stop the collection.

Retain the last successfully applied corpus and any raw runs it references for normal
incremental comparisons. Do not delete a run that an active preparation or reused corpus
still depends on. Old proposals, reports and abandoned runs can be removed once no longer
needed. A deliberate fresh-checkout cleanup may remove all ignored imports; the next update
then fetches sources and prepares without `--previous`. Keep local credentials/configuration
and all tracked catalogs, tools, fixtures and generated shipping addons.

## Regression coverage

| Contract | Tests |
| --- | --- |
| Builds, native/community/fallback priority, exact provenance, context and placeholders | `tests/python/test-fill-official-text.py`, `test-official-text-policy.py` |
| All four providers, newest-build authoring evidence, accepted translations and captured objectives | `tests/python/test-import-policy.py` |
| First import without history, incremental scope, newer providers, manual fixes, repaired English pairs and preflight conflicts | `tests/python/test-import-policy.py` |
| Questie English pairing, paragraph preservation and ambiguous summaries | `tests/python/test-translation-corpus.py` |
| Pilot classification through verified shared policy, independently checked rendering | `tests/python/test-template-pilot-policy.py`, `test-template-pilot-harness.py` |
| Canonical JSON without text/value changes | `tests/python/test-catalog-format.py`, CI `format-catalogs.py --check` |
