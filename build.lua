--[==========================================================================[--
    L3BUILD FILE FOR DOCEXT                      Copyright (C) by Mingyu Xia
--]==========================================================================]--

--[==========================================================================[--
    Basic Information: Do Check Before Push
--]==========================================================================]--
module              = "docext"
version             = "v0.3A"
date                = "2026-12-07"
maintainer          = "Mingyu Xia"
uploader            = "Mingyu Xia"
maintainid          = "myhsia"
email               = "myhsia@outlook.com"
repository          = "https://github.com/" .. maintainid .. "/" .. module
summary             = "Extension for documenting the LaTeX source files"
description         = "The `docext` package is an extension for documenting the LaTeX source files."

--[==========================================================================[--
    Configuration: Check, Tag, Pack, Upload     Do NOT Modify if Unnecessary
--]==========================================================================]--
checkengines        = {"pdftex", "xetex", "uptex", "luatex"}
cleanfiles          = {"*.log", "*.pdf", "*.zip", "*.curlopt"}
ctanzip             = module
excludefiles        = {"*~"}
textfiles           = {"README.md", "LICENSE", "*.lua"}
typesetexe          = "latexmk -pdf -pdflatex=pdflatex-dev"
typesetruns         = 1
uploadconfig  = {
  note              = "0.2E is still pending. Please merge this 0.2F upload with the pending 0.2E update; 0.2F fixes the keyval label alignment introduced by the tagging support and should be the current release.",
  announcement_file = "announcement.md",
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
}

local extract_changes = dofile("scripts/extract-changes.lua")

local function readfile(path)
  local handle = assert(io.open(path, "rb"))
  local content = handle:read("*a")
  handle:close()
  return content
end

local function changelog(names)
  local argv = {
    module .. ".dtx", "all", "--repo", changelog_repo, "-o", "CHANGELOG.md"
  }
  local versions = {}
  for name in pairs(changelog_tags) do versions[#versions + 1] = name end
  table.sort(versions)
  for _, name in ipairs(versions) do
    argv[#argv + 1] = "--tag"
    argv[#argv + 1] = name .. "=" .. changelog_tags[name]
  end
  local errorlevel = extract_changes.main(argv)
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
