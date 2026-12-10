--[==========================================================================[--
    L3BUILD FILE FOR DOCEXT                      Copyright (C) by Mingyu Xia
--]==========================================================================]--

--[==========================================================================[--
    Basic Information: Do Check Before Push
--]==========================================================================]--
module              = "docext"
version             = "v0.3B"
date                = "2026-12-10"
maintainer          = "Mingyu Xia"
uploader            = "Mingyu Xia"
maintainid          = "myhsia"
email               = "myhsia@outlook.com"
repository          = "https://github.com/" .. maintainid .. "/" .. module
summary             = "Extension for documenting LaTeX source files, with a changelog extractor"
description         = "The `docext` package is an extension for documenting the LaTeX source files, with a Lua changelog extractor."

--[==========================================================================[--
    Configuration: Check, Tag, Pack, Upload     Do NOT Modify if Unnecessary
--]==========================================================================]--
checkengines        = {"pdftex", "xetex", "uptex", "luatex"}
installfiles        = {"*.sty", "*.lua"}
tdslocations        = {
  "tex/latex/docext/docext.sty",
  "tex/luatex/docext/docext-extract-changes.lua",
}
cleanfiles          = {"*.log", "*.pdf", "*.zip", "*.curlopt"}
ctanzip             = module
excludefiles        = {"*~"}
textfiles           = {"README.md", "LICENSE", "build.lua"}
typesetexe          = "latexmk -pdf -pdflatex=pdflatex-dev"
typesetruns         = 1
function update_tag(file, content, tagname, tagdate)
  tagname = version
  tagdate = date
  if string.match(file, module .. ".dtx$") then
    content = string.gsub(content,
      "%%<%+!driver>\\GetIdInfo $Id: " .. module .. ".dtx " ..
      "v%d+%.%d+%a+ %d+%-%d+%-%d+ (.-)<(.-)>",
      "%%<+!driver>\\GetIdInfo $Id: "  .. module .. ".dtx " ..
      tagname .. " " .. tagdate .. " " .. maintainid .. "<" .. email .. ">")
  end
  return content
end

--[================== "Hacks" to `l3build` | Do not Modify ==================]--
function docinit_hook()
  cp(ctanreadme, unpackdir, currentdir)
  return 0
end
function tex(file,dir,cmd)
  dir = dir or "."
  cmd = cmd or typesetexe
  if os.getenv("WINDIR") ~= nil or os.getenv("COMSPEC") ~= nil then
    upretex_aux = "-usepretex=\"" .. typesetcmds .. "\""
    makeidx_aux = "-e \"$makeindex=q/makeindex -s " .. indexstyle .. " %O %S/\""
    sandbox_aux = "set \"TEXINPUTS=../local;%TEXINPUTS%;\" &&"
  else
    upretex_aux = "-usepretex=\'" .. typesetcmds .. "\'"
    makeidx_aux = "-e \'$makeindex=q/makeindex -s " .. indexstyle .. " %O %S/\'"
    sandbox_aux = "TEXINPUTS=\"../local:$(kpsewhich -var-value=TEXINPUTS):\""
  end
  return run(dir, sandbox_aux .. " " .. cmd         .. " " ..
                  upretex_aux .. " " .. makeidx_aux .. " " .. file)
end

--[==========================================================================[--
    CHANGELOG: Regenerated from the dtx `\changes` entries
--]==========================================================================]--
changelog_repo = maintainid .. "/" .. module

-- The release tags of this package are dates, while a changelog heading names
-- the version.  The map keeps the heading `docext-vX` and points its link at
-- the date tag the release actually carries; add one line at each release.
local changelog_tags = {
  ["v0.1A"] = "2026-06-07",
  ["v0.2A"] = "2026-06-13",
  ["v0.2B"] = "2026-06-27",
  ["v0.2C"] = "2026-07-01",
  ["v0.2D"] = "2026-11-06",
  ["v0.2E"] = "2026-11-07",
  ["v0.2F"] = "2026-11-08",
  ["v0.3A"] = "2026-12-07",
  ["v0.3B"] = "2026-12-10",
}

-- The extractor is generated from `docext.dtx`; keep the tracked copy under
-- `scripts/` in step with it after an unpack.  The target list captures the
-- original function, so both the global and the target are replaced.
local l3build_unpack = target_list.unpack.func
function unpack(names)
  local errorlevel = l3build_unpack(names)
  if errorlevel ~= 0 then return errorlevel end
  mkdir("scripts")
  return cp("docext-extract-changes.lua", unpackdir, "scripts")
end
target_list.unpack.func = unpack

local extract_changes
local function changes_module(fresh)
  if extract_changes then return extract_changes end
  local unpacked = unpackdir .. "/docext-extract-changes.lua"
  local tracked = "scripts/docext-extract-changes.lua"
  local path
  if fresh then
    if unpack() ~= 0 then return nil end
    path = unpacked
  elseif fileexists(unpacked) then
    path = unpacked
  elseif fileexists(tracked) then
    path = tracked
  else
    if unpack() ~= 0 then return nil end
    path = unpacked
  end
  if not fileexists(path) then return nil end
  extract_changes = dofile(path)
  return extract_changes
end

local function readfile(path)
  local handle = assert(io.open(path, "rb"))
  local content = handle:read("*a")
  handle:close()
  return content
end

local ctan_form = {
  note              = "",
  -- v0.3B is the filename-only correction requested by TeX Live: no CTAN
  -- announcement.  Remove this field for the next normal release so the
  -- announcement is generated from CHANGELOG.md again.
  announcement      = "",
  pkg               = module,
  version           = version .. " " .. date,
  author            = maintainer,
  uploader          = uploader,
  email             = email,
  summary           = summary,
  description       = description,
  license           = "lppl1.3c",
  ctanPath          = "/macros/latex/contrib/" .. module,
  home              = "",
  bugtracker        = repository .. "/issues",
  support           = repository .. "/issues",
  repository        = repository,
  development       = "https://github.com/" .. maintainid,
  update            = true
}

-- The announcement is built on first access from the newest CHANGELOG.md
-- section, so `check`, `doc` and `ctan` do not need the extractor; `upload`
-- does.  The tracked extractor is enough for `ctan.yaml`, which has no
-- unpacked tree.
setmetatable(ctan_form, {
  __index = function(form, key)
    if key ~= "announcement" then return nil end
    local changes = changes_module(false)
    if not changes then return nil end
    local value = changes.announcement{
      changelog = readfile("CHANGELOG.md"),
      subject   = module .. " " .. version .. ": " .. summary,
      url       = repository .. "/blob/main/CHANGELOG.md",
      limit     = 8192,
    }
    rawset(form, key, value)
    return value
  end,
})
uploadconfig = ctan_form

local function changelog(names)
  local changes = changes_module(true)
  if not changes then return 1 end
  local errorlevel = changes.write{
    files  = {module .. ".dtx"},
    target = "all",
    repo   = changelog_repo,
    tags   = changelog_tags,
    output = "CHANGELOG.md",
  }
  if errorlevel ~= 0 then return errorlevel end
  local content = readfile("CHANGELOG.md")
  for byte = 0, 5 do
    if content:find(string.char(byte), 1, true) then
      print("CHANGELOG.md still contains an extractor placeholder")
      return 1
    end
  end
  local tag = changelog_tags[version] or (module .. "-" .. version)
  local heading = "## [" .. module .. "-" .. version .. "](" ..
                  repository .. "/releases/tag/" .. tag .. ")"
  if content:sub(1, #heading) ~= heading then
    print("CHANGELOG.md does not start with the release heading")
    return 1
  end
  -- Every entry keeps its version and date on its own line, and no entry of
  -- the released version is dated after build.lua's release date.
  local source = readfile(module .. ".dtx")
  local stamped = version:gsub("%p", "%%%0")
  local latest
  for line in (source .. "\n"):gmatch("(.-)\n") do
    if line:find("\\changes{", 1, true)
       and line:match("^%%%s*\\changes") then
      if not line:match("^%%%s*\\changes{v[%w%.]+}{%d%d%d%d/%d%d/%d%d}{") then
        print("a \\changes entry does not keep its version and date on one line")
        return 1
      end
    end
    local entry_date = line:match("\\changes{" .. stamped .. "}{([%d/]+)}")
    if entry_date and (not latest or entry_date > latest) then
      latest = entry_date
    end
  end
  if latest and latest:gsub("/", "-") > date then
    print("a \\changes entry of " .. version .. " is later than the release date")
    return 1
  end
  print("Wrote CHANGELOG.md")
  return 0
end

target_list.changelog =
  {
    desc = "Regenerates CHANGELOG.md from the \\changes entries",
    func = changelog
  }

local function release_notes(names)
  local changes = changes_module(false)
  if not changes then return 1 end
  io.write(changes.newest(readfile("CHANGELOG.md")), "\n")
  return 0
end

target_list["release-notes"] =
  {
    desc = "Prints the newest CHANGELOG.md section for the GitHub release",
    func = release_notes
  }
