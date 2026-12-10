---
name: docext
description: Use when working on docext — the codemo/conodemo/keyval documentation extension, its tagging support, its four-engine tests, or its GitHub-Actions CTAN release.
license: MIT
compatibility: opencode
metadata:
  audience: maintainers
  scope: project
---

# docext

`docext` extends the LaTeX `doc`/`l3doc` documentation classes.  A session needs
this skill because `codemo` is an I/O-plus-layout environment, not a simple
verbatim wrapper, and because the package is released by a push that changes
`CHANGELOG.md` rather than by a local upload; the CTAN announcement and release
notes are generated from the newest changelog section.

## Repository rules

Repo etiquette, the git/PR workflow, LaTeX style, `expl3` source style, manuals
and DocStrip, tooling and upkeep are **machine-global**: see the `repo-rules`
skill.  This skill carries only the project's architecture.

## Background

The package has four interfaces:

- `\keys`, `\val`, `\TF`, `\TTF`, `\TFF`, and the `keyval` environment for
  typesetting key-value lists.  They share `enumitem` and the `keyval` list
  setup (`\setlist[keyval]` pins `labelwidth` and `labelindent` to
  `\marginparwidth`, with no left margin and no label separation).
- `codemo`/`codemo*`, which write a verbatim body to
  `\jobname.codemo.vrb`, then typeset the code in a monospaced `\parbox` and
  execute the body in a second `\parbox` inside `\fbox` frames.  The width
  ratio comes from the `ratio` package option (default `.625`).
- `conodemo`, which shares that start/finish machinery and draws only the
  `codemo*` code panel.  Its body is typeset and never executed.
- A small set of `l3doc` patches: `\meta`, the section counter at the start of
  a `documentation` environment, the `macrocode` font, and the `l3doc`
  warning filter.

## Current work

`codemo` is the part that needs care.  `\@@_codemo_start:` opens the write
stream and lets `verbatim` process the body; `\@@_codemo_finish:` closes it and
counts its lines; `\@@_codemo_panel:nnn` draws one framed panel; and
`\@@_codemo_end:Nn` assembles the two panels of `codemo`/`codemo*`.
`\@@_conodemo_end:` draws the single `codemo*` code panel and omits
`\file_input:n`, so a `conodemo` body is never executed.  The panel helper owns
the single left inset, `2\smallttwd − \fboxsep`, so the content begins two
code-font characters from the inner frame edge in every panel.  Each written
code line loses up to `gobble` leading spaces (literal per line, default 2;
`gobble = 0` keeps the source).  The result panel starts with
`\mode_leave_vertical:` so a body that is a single vertical box (for example
LuaCJK's `CJKfilltwosides`) does not shrink the panel.  The panel widths use
`\dim_eval:n`, not `\setlength` arithmetic, so the package works in `article`
without `calc`.

Tagging is enabled by the document, not by the package: the manual driver
declares `\DocumentMetadata{tagging=on,pdfversion=1.7,lang=en-US}` and loads
`latex-lab-testphase-l3doc`.  With tagging on, the code panel is `Code`
(the `verbatim` role), the result panel is a text block, and the frames are
artifacts.  The package itself must not depend on `tagpdf` at run time.

The `arguments` environment is `l3doc`'s, and it passes `enumitem` keys
(`nolistsep`, `labelsep=*`) that the tagging list code rejects.  The docext
manual uses `itemize` in that one place; do not patch `arguments` globally.

`keyval` is an enumitem list, and the tagging emulation does not reproduce
enumitem's widest-label width.  Its `\setlist` pins
`labelwidth = \marginparwidth` and `labelindent = -\marginparwidth`
(`\keys` scales a wider label against the same length), so the `=` signs keep
one column in tagged and untagged documents.  `keyval01.lvt` keeps the list
compiling under tagging; the visible column is checked in the tagged manual.

## Conventions

- `%<@@=docext>` names the namespace; private names are `\@@_...`.
- `codemo` and `conodemo` are kept outside `\TEST` in tests because a verbatim
  body cannot be read from a macro argument.
- The test matrix is `pdftex`, `xetex`, `uptex`, `luatex`.  A transcript that
  depends on a font loaded only by upTeX needs `name.uptex.tlg`; l3build picks
  it automatically.
- The manual is tagged by default, so `l3build doc` is a tagging test too.
- `build.lua`'s `date` is the release date and the Git tag name; a second
  release on the same day would collide.

## Changelog

`CHANGELOG.md` is generated from the `\changes` entries in `docext.dtx` by
`l3build changelog`, which uses the extractor generated from the `lua-tool`
block of the same `dtx`.  `l3build unpack` writes the tracked copy to
`scripts/docext-extract-changes.lua`; its comments are prose outside `macrocode` in
the `dtx`.  An entry is feature-level, belongs to the version that shipped it,
and carries the commit's date:

```tex
% \changes{v0.3A}{2026/12/07}{Provide \env{conodemo}, ...}
```

Keep the version and date on the first line; continuation lines start with `%`.
Use the extractor's markup (`\tn`, `\keys`, `\env`, `\pkg`, `\cls`, `\texttt`,
`|…|`), not `\val` or `\meta`.  A project calls the module with
`M.write{ files = …, target = …, repo = …, tags = …, output = … }` or
`M.changelog{…}`; `M.main` is a compatibility command line for LuaCJK.  The
file installs at `tex/luatex/docext/docext-extract-changes.lua`, so a project can
`dofile(kpse.find_file("docext-extract-changes.lua", "lua"))` once docext is in TeX
Live.  The heading names `docext-vX`; the `changelog_tags` table in `build.lua`
gives its link the date tag.  CI fails when the committed `CHANGELOG.md` or
`scripts/docext-extract-changes.lua` is stale.

## Workflows and validation

```bash
l3build unpack             # docext.sty, README.md and scripts/docext-extract-changes.lua
l3build check              # four engines, must print "All checks passed"
l3build save <name>        # bare name, no .lvt
l3build doc                # tagged manual, no tagpdf errors or Parent-Child warnings
l3build tag
l3build changelog          # CHANGELOG.md from the \changes entries
l3build ctan               # docext.zip, with build.lua but without the derived extractor
l3build install --dry-run  # tex/latex/docext/docext.sty and tex/luatex/docext/docext-extract-changes.lua
bash scripts/check-extract-changes.sh   # six IDENTICAL lines against ctex-kit
```

Release:

1. bump `version`/`date` in `build.lua`;
2. add the release's `\changes` entries, run `l3build unpack` and
   `l3build changelog`;
3. run the checks and `l3build doc`;
4. commit and push to `main` **with a change to `CHANGELOG.md`**;
5. `release.yaml` checks the generated extractor and `CHANGELOG.md`, runs
   `l3build tag`, `l3build ctan --dev`, and `l3build upload`, composes the
   GitHub release notes from the newest `CHANGELOG.md` section, creates the
   date tag and the GitHub release.

Do not run `l3build upload` locally.  After CTAN processes the release, install
with `sudo l3build install --full`.
