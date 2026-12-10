## [docext-v0.3B](https://github.com/myhsia/docext/releases/tag/2026-12-10)

- Rename the runtime extractor to `docext-extract-changes.lua`, as the TeX Live maintainers requested; load it with `kpse.find_file`.

## [docext-v0.3A](https://github.com/myhsia/docext/releases/tag/2026-12-07)

- Ship `extract-changes.lua` as a runtime Lua module, installed at `tex/luatex/docext/extract-changes.lua`; a project can `dofile` it and call `M.changelog` or `M.write`.
- The extractor takes its output, repository and tag map as fields of the argument table (`output`, `repo`, `tags`); the command line stays as a compatibility wrapper.
- Provide `conodemo`, the code panel of `codemo*` on its own: its body is typeset but never executed.
- Provide the `gobble` option: each code line loses up to that many leading spaces before it is written (default 2; `gobble = 0` keeps the source indentation), in `codemo`, `codemo*` and `conodemo`.
- The panels of `codemo`, `codemo*` and `conodemo` share one helper; the inset is `2\smallttwd - \fboxsep`, so the content begins `2\smallttwd` from the inner frame edge, and the starred panels and `conodemo` keep their width with that inset inside it.

## [docext-v0.2F](https://github.com/myhsia/docext/releases/tag/2026-11-08)

- Pin the label width of `keyval` to `\marginparwidth` and hang the label left by the same amount, so the tagging emulation of `enumitem` keeps the `=` column.

## [docext-v0.2E](https://github.com/myhsia/docext/releases/tag/2026-11-07)

- With `\DocumentMetadata{tagging=on}`, the code panel of `codemo` is tagged as code, its result panel as a text block, and the frames as artifacts; under `l3doc`, load `latex-lab-testphase-l3doc` as well.

## [docext-v0.2D](https://github.com/myhsia/docext/releases/tag/2026-11-06)

- The result panel of `codemo` starts by leaving vertical mode, so a body that is a single vertical box keeps the panel width.
- Evaluate the panel widths with `\dim_eval:n`, so `codemo` works in the `article` class without `calc`.

## [docext-v0.2B](https://github.com/myhsia/docext/releases/tag/2026-06-27)

- Inside `keyval`, `\keys` scales a label wider than `\marginparwidth` by five sixths and warns when it exceeds 1.2 `\marginparwidth`, so an overlong key keeps the value column.

## [docext-v0.2A](https://github.com/myhsia/docext/releases/tag/2026-06-13)

- Rename the package from `docode` to `docext`; `\docodeset` becomes `\docextset`.
- Under `l3doc`, reset the `section` counter at the beginning of `documentation`, so the two language parts of a bilingual manual share one numbering.
- Provide `\val`, which typesets a value with the `font`, `color` and `delimiter` options and surrounds it with `\meta`.
- The `delimiter` of `\keys` and `\val` is followed by `\allowbreak`, so a long list can break after a comma or a bar.
- Provide the `\tinyttwd` to `\Hugettwd` dimensions, the width of one typewriter letter at each font size, recomputed at `\begindocument`; `codemo` uses them for its inset and panel height.

## [docext-v0.1A](https://github.com/myhsia/docext/releases/tag/2026-06-07)

- Fix the `doc` package under pTeX and upTeX: `\prepare@family@series@update` is redefined, so the `\settowidth` of `\MacroIndent` no longer raises an error.
- Support the `l3doc`, `ltxdoc` and `article` classes: the argument of `\meta` is boxed, the syntax warning of `l3doc` is suppressed, the `macrocode` font is set to `\ttfamily`, and `doc` is loaded where `l3doc` has not done so.
- Provide the package options `color`, `font`, `delimiter` and `ratio`, and `\docodeset` to change them in the document; `color` accepts an `xcolor` name or an HTML value.
- Provide `\keys` with the `font`, `color`, `delimiter` and `emph` options; inside `keyval` it appends the `=` of the value column.
- Provide `\TF`, `\TTF` and `\TFF` for Boolean-choice values.
- Provide the `keyval` environment, an `enumitem` list for the key--value pairs.
- Provide `codemo` and `codemo*`: the body is written to `\jobname.codemo.vrb`, set in a code panel, and the unstarred form executes it in a second panel; the star stacks the two panels, and the widths follow the `ratio` option.
