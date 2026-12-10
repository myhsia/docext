# docext

`docext` is a documentation package for LaTeX source files.  It extends the
`doc`/`l3doc` documentation classes with an elegant key-value list, the
`codemo` environment (code and its result side by side), the `conodemo`
environment (code in a frame, not executed), and a tagging-safe manual.
Everything ships from the single source `docext.dtx`: the derived
`docext.sty`, the generated `README.md`, the generated `CHANGELOG.md`, the Lua
extractor `docext-extract-changes.lua`, and the manual `docext.pdf`.  The package is
used by the manuals of `LuaCJK` and `notebeamer`, but it has no dependency on
either of them.

## Shared rules

Repo etiquette, Python style, the git/PR workflow, LaTeX style, `expl3` source
style, manuals and DocStrip, tooling and upkeep are **machine-global**: see the
`repo-rules` skill at `~/.config/opencode/skills/repo-rules/SKILL.md`.  Do not
copy them here; state only the exceptions this repository makes.

## Environment

TeX Live 2026; every command runs from the repository root, where `build.lua`
lives.  The test matrix is the four engines `pdftex`, `xetex`, `uptex`, and
`luatex`; the manual is typeset with `pdflatex-dev` through `latexmk -pdf`.
The release is made by GitHub Actions, not by a local `l3build upload`.

Entry points:

- `l3build` (`unpack`, `check`, `save`, `doc`, `tag`, `changelog`, `ctan`);
- `.github/workflows/test.yaml` for the engine matrix and the changelog check;
- `.github/workflows/release.yaml` for the CTAN upload and GitHub release.

## Project layout

| path | what it is |
| --- | --- |
| `docext.dtx` | the single source: README, driver, user documentation, implementation, and the Lua changelog extractor |
| `docext.ins` | DocStrip map from the `dtx` blocks to `docext.sty`, `README.md` and `docext-extract-changes.lua` |
| `build.lua` | `l3build` configuration: module `docext`, version and date, four test engines, `typesetexe = latexmk -pdf -pdflatex=pdflatex-dev`, `installfiles`/`tdslocations` (the Lua extractor installs at `tex/luatex/docext/docext-extract-changes.lua`), the CTAN `uploadconfig`, `update_tag`, the `docinit_hook` that copies the generated README back to the root, the unpack wrapper that keeps `scripts/docext-extract-changes.lua` in step, and the `changelog` target that regenerates `CHANGELOG.md` from the `\changes` entries with the generated extractor |
| `scripts/docext-extract-changes.lua` | generated from the `lua-tool` block of the `dtx` and tracked for the raw download LuaCJK uses; it exports `changelog`, `write`, `newest` and `announcement`, and keeps the old `main` command line as a compatibility wrapper.  Installed at `tex/luatex/docext/docext-extract-changes.lua` |
| `scripts/check-extract-changes.sh` | runs `l3build unpack`, regenerates the six changelogs of a `ctex-kit` checkout (default `../ctex-kit`, or `CTEX_KIT=<dir>`) with the generated extractor, and compares them byte for byte: exit 0 all identical, 1 a difference, 2 cannot run; `--quiet` prints only the differences |
| `CHANGELOG.md` | user-visible changes, newest first, generated from the `\changes` entries by `l3build changelog` |
| `testfiles/codemo01.lvt` + `.tlg` | panel-width regression for a text body and a one-box body |
| `testfiles/conodemo01.lvt` + `.tlg` | `conodemo` never executes its body; width and line-count height regression |
| `testfiles/gobble01.lvt` + `.tlg` | `gobble` removes at most the requested number of leading spaces from each code line |
| `testfiles/keyval01.lvt` + `.tlg` | `keyval` compiles under tagging; the visual `=` column is checked in the tagged manual |
| `testfiles/tagging01.lvt` + `.tlg` (+ `.uptex.tlg`) | `codemo` and `conodemo` under `\DocumentMetadata{tagging=on}` where the engine supports tagging; the upTeX transcript is engine-specific because that engine loads `cmex10` |
| `.github/workflows/test.yaml` | `l3build check --dev` on Ubuntu, macOS and Windows; the Ubuntu leg also checks `CHANGELOG.md` and the extractor against `ctex-kit`; uploads `build/**/*.diff` and `.fc` on failure |
| `.github/workflows/release.yaml` | triggered by a push that changes `CHANGELOG.md`; checks the generated extractor and `CHANGELOG.md`, runs `l3build tag`, `l3build ctan --dev`, `l3build upload`, composes the release notes from the newest `CHANGELOG.md` section, and creates the date tag and the GitHub release |
| `.github/workflows/cache.yaml` | daily TeX Live cache refresh on the three operating systems |
| `.github/tl_packages` | the TeX Live packages CI installs; the tagging jobs need `latex-lab` and `tagpdf` |
| `README.md` | generated from the `<readme>` block of the `dtx` |
| `docext.pdf` | the generated manual |
| `LICENSE` | the LPPL text |

Generated, never edited by hand: `docext.sty`, `README.md`, `CHANGELOG.md`,
`scripts/docext-extract-changes.lua`, `docext.pdf`, `*.zip`, `build/`.

## Conventions and pitfalls

- **One source.** Edit `docext.dtx`; `l3build unpack` regenerates
  `docext.sty`, `README.md` and `scripts/docext-extract-changes.lua`.  A change to a
  derived file that is not in the `dtx` is lost at the next unpack.
- **`codemo` and `conodemo` are I/O environments.** `\@@_codemo_start:` opens
  `\jobname.codemo.vrb` and writes the verbatim body through
  `\verbatim@processline`; `\@@_codemo_finish:` closes it, counts its lines,
  and `\@@_codemo_panel:nnn` builds one `\fbox`/`\parbox` panel.
  `\@@_codemo_end:Nn` draws the two panels of `codemo`/`codemo*`;
  `\@@_conodemo_end:` draws the single code panel and never calls
  `\file_input:n`, so a `conodemo` body is typeset but not executed.  The
  result panel starts with `\mode_leave_vertical:` so a body that is one
  vertical box keeps the panel width.  A change to the panel must preserve
  that vertical-mode start.
- **The `codemo` geometry is canonical here.** Each panel is a
  `\parbox[c][<n>\baselineskip + .48ex]`, centred vertically, where `<n>` is
  the line count of the body.  The content begins `2\smallttwd` from the
  inner frame edge: the panel body is `\small`, and the inset is
  `2\smallttwd − \fboxsep`, so `\fboxsep` is not added on top.  Unstarred, the
  code panel is `0.96 × ratio × \linewidth − inset` and the result panel
  `0.96 × (1 − ratio) × \linewidth − inset`; starred, both are
  `0.96 × \linewidth − .8pt`, stacked, with the inset inside that width.
  `conodemo` is the starred code panel alone: `0.96 × \linewidth − .8pt`,
  also with the inset inside.  `ratio` is the package option (default `.625`).
  The `\fbox` adds `\fboxsep` around the parbox; on the left it is absorbed by
  the reduced inset.  Each code line loses up to `gobble` leading spaces when
  it is written (literal per line, tabs untouched, default 2), so the panel and
  the executed demo read the same dedented file; `gobble = 0` keeps the source
  indentation.  A document that reports or asserts a panel size quotes these
  expressions, not a measured pixel.
- **`codemo` works in `article`.** The panel widths and heights are arithmetic,
  so both are evaluated with `\dim_eval:n`; `\setlength` understands the
  addition and subtraction only with `calc` loaded, which `l3doc` provides and
  `article` does not.  Without it, the height's `+ .48ex` is left in the input
  stream and typeset inside the frame.  The test therefore uses
  `\documentclass{article}`.
- **Tagging is a document property.** The package does not load `tagpdf` and
  must not: tagging is enabled by `\DocumentMetadata{tagging=on}` before
  `\documentclass`.  Under `l3doc`, the document also loads
  `latex-lab-testphase-l3doc`; the manual driver does this.  `codemo`'s code
  panel (and the only panel of `conodemo`) becomes `Code`, `codemo`'s result
  panel a text block, and the frames are artifacts.
- **`arguments` is an `l3doc` environment, not docext's.** It passes
  `enumitem` keys that the tagging list code rejects.  The docext manual avoids
  it in that one spot; do not redefine it globally just for docext.
- **`keyval` pins its label width.**  `latex-lab`'s `enumitem` emulation does
  not reproduce enumitem's widest-label calculation; left at its default, the
  labels sit at the text margin and the `=` signs lose their column.  The
  `\setlist[keyval]` therefore sets `labelwidth = \marginparwidth` and
  `labelindent = -\marginparwidth`; `\keys` already scales a wider label
  against the same length, so this is the upper bound.  Keep the two values
  equal, or the value column moves.
- **`enumitem` is a runtime dependency.** `\setlist[keyval]` and the `keyval`
  environment rely on it; the manual also loads `verbatim` and `xcolor`.
- **Names use `@@`.** The `dtx` sets `%<@@=docext>` in the implementation; every
  private name is written `\@@_...`, `\l_@@_...`, etc.  DocStrip expands the
  leading `@@` to `__docext`.
- **The manual is tagged by default.** The driver starts with
  `\DocumentMetadata{tagging=on,pdfversion=1.7,lang=en-US}` and loads
  `latex-lab-testphase-l3doc`.  `l3build doc` must finish without tagpdf errors
  or `Parent-Child` warnings.
- **The engine matrix includes upTeX.** A test whose transcript depends on a
  font loaded only by pTeX/upTeX needs an engine-specific `.tlg`
  (`name.uptex.tlg`); `l3build` selects it automatically.
- **The changelog comes from `\changes`.**  Every user-visible change gets a
  `% \changes{vX}{YYYY/MM/DD}{…}` entry at the code it describes, in the
  version that ships it and dated by the commit that introduced it.  Keep the
  version and date on the entry's first line; continuation lines start with
  `%`.  Use the extractor's markup (`\tn`, `\keys`, `\env`, `\pkg`, `\cls`,
  `\texttt`, `|…|`), not `\val` or `\meta`.  The extractor itself lives in the
  `lua-tool` block of the `dtx`; its comments are prose outside `macrocode`,
  and `l3build unpack` writes `scripts/docext-extract-changes.lua` from it.  A
  `build.lua` should `dofile` that file and call `M.write{…}` or
  `M.changelog{…}`; `M.main` is a compatibility command line for LuaCJK.
  `M.write` takes the output path as `o.output`, not as a command-line option.
  The file installs at `tex/luatex/docext/docext-extract-changes.lua`, so a project
  can `dofile(kpse.find_file("docext-extract-changes.lua", "lua"))` once docext is in
  TeX Live.  `l3build changelog` regenerates `CHANGELOG.md`; CI fails when the
  committed file is stale.  The heading names the version (`docext-vX`), while
  `build.lua`'s `changelog_tags` points its link at the date tag the release
  carries.
- **Release is a push, not an upload.** Bump `version` and `date` in
  `build.lua`, add the release's `\changes` entries, run `l3build unpack` and
  `l3build changelog`, run the local checks, then commit and push.  The push
  changes `CHANGELOG.md`, which starts `release.yaml`; the workflow checks the
  generated extractor and `CHANGELOG.md`, runs `l3build tag` (the `\GetIdInfo`
  line in the `dtx`), `l3build ctan --dev`, and `l3build upload`.  The CTAN
  announcement and the GitHub release notes are generated from the newest
  `CHANGELOG.md` section; there is no hand-written announcement file.  Do not
  run `l3build upload` locally.  The CTAN archive carries `build.lua` but does
  **not** carry the derived `docext-extract-changes.lua`: the `.ins` generates it,
  and `l3build install` puts it at
  `tex/luatex/docext/docext-extract-changes.lua`.
- **The date tag is the release date.** The workflow names the tag after
  `build.lua`'s `date`; a second release on the same day would collide, so move
  the date forward before another release.
- **`uploadconfig.note` is the CTAN-internal channel.** Use it to ask the CTAN
  maintainers to merge a pending upload or to explain a patch release.  It is
  not part of the announcement and never appears in the GitHub release notes.

## Workflows

```bash
l3build unpack        # ~2 s, docext.sty, README.md and scripts/docext-extract-changes.lua
l3build check         # ~1 min, four engines
l3build check codemo01
l3build save codemo01 # bare test name, no extension
l3build doc           # ~20 s, tagged manual, needs latex-lab and tagpdf
l3build tag           # syncs \GetIdInfo with build.lua
l3build changelog     # ~2 s, CHANGELOG.md from the \changes entries
l3build ctan          # builds docext.zip
l3build install --dry-run  # prints the TDS locations, installs nothing
```

The release itself:

```bash
# after the local checks pass
git push origin main   # the commit must change CHANGELOG.md
```

CI then runs `l3build tag`, `l3build ctan --dev`, `yes y | l3build upload`,
creates tag `<date>`, and publishes the GitHub release.  CTAN sends the
confirmation mail; after it processes the package, a local
`sudo l3build install --full` installs it into TeX Live.

## Validation

- `l3build check` must print `All checks passed` on all four engines; the
  `.tlg` baselines must match byte for byte.  A difference is a behaviour
  change until proven otherwise.
- `l3build doc` must finish with no `^!` error, no tagpdf `Error`, and no
  `Parent-Child` warning; the manual must contain a `/StructTreeRoot`.
- The tagging test is deliberately engine-neutral except for the upTeX
  transcript; when changing `codemo`'s logging, regenerate both the common
  `.tlg` and `tagging01.uptex.tlg`.
- `keyval01` is a compile smoke test for the list under tagging; the visible
  `=` column is checked in the tagged manual, where all four keys must share
  one x position.
- `codemo01` compares the natural width of the panel line for a text body and
  for a one-box body; only the difference is printed (`0.0pt`), so one
  baseline serves every engine.
- `conodemo01` puts an undefined control sequence in the body, so an execution
  would raise an error; it compares one-line and two-line bodies, printing the
  width difference (`0.0pt`) and the height difference after subtracting
  `\baselineskip` (`0.0pt`), so one baseline serves every engine.
- `tagging01` covers both `codemo` and `conodemo` under tagging; the upTeX
  transcript differs because that engine loads `cmex10`.
- `l3build ctan` must produce `docext.zip`; the release workflow uploads it.
- `l3build changelog` must leave `git diff --exit-code CHANGELOG.md` clean; the
  first heading must be the released version and no entry of that version may
  be dated after `build.lua`'s date.
- `l3build unpack` must leave `git diff --exit-code scripts/docext-extract-changes.lua`
  clean: the tracked copy is generated from the `lua-tool` block and is what
  LuaCJK downloads.
- `bash scripts/check-extract-changes.sh` must print six `IDENTICAL` lines
  against a clean `ctex-kit` checkout (`CTEX_KIT=<dir>` for a copy; the
  default `../ctex-kit` is used when it is clean).  It runs `l3build unpack`
  first, so it tests the generated extractor.  A difference means the extractor
  and a committed changelog disagree; do not regenerate the ctex-kit files.
- `l3build install --dry-run` must print
  `tex/latex/docext/docext.sty` and
  `tex/luatex/docext/docext-extract-changes.lua`.
- `l3build ctan` must put `build.lua` in `docext.zip` and must not put the
  derived `docext-extract-changes.lua` in it; the `.ins` generates the Lua file for
  CTAN and TeX Live.

## CI

- `test.yaml`: every push to any branch and every pull request; three
  operating systems, `l3build check --dev`; the Ubuntu leg also unpacks, checks
  the generated `scripts/docext-extract-changes.lua`, checks `CHANGELOG.md` and runs
  the extractor against `ctex-kit`; failure artifacts are
  `docext-diff-<short-sha>-<os>`.
- `release.yaml`: a push that changes `CHANGELOG.md` (or manual dispatch);
  Ubuntu only; unpack, generated-extractor check, `CHANGELOG.md` check, tag,
  CTAN upload, release-notes composition, date tag, GitHub release.
- `cache.yaml`: daily at 09:41 UTC, three operating systems, refreshes the
  TeX Live cache.
- Local and CI use TeX Live 2026; the parity risks are `.github/tl_packages`
  and the `latex-lab`/`tagpdf` versions.

## Git style

See the global `repo-rules` skill: `type(scope): summary`, commit only when
asked, never commit generated output or secrets.  Scopes used here: `codemo`,
`keys`, `l3doc`, `tagging`, `docs`, `ci`, `release`, `build`.
