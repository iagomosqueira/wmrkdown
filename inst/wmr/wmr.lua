-- wmr.lua - WMR report wrapper (cover, colophon, contents, quality assurance,
-- justification and back cover) for the wmr-docx Quarto format. All fields are
-- read from the YAML front matter; the body is placed between the front and
-- back matter, with the body's References section moved after Quality Assurance.

local cwd = pandoc.system.get_working_directory()

-- path from directory `base` to `target`, both absolute; Pandoc resolves
-- image paths relative to the working directory and mangles absolute ones
local function relpath(target, base)
  local t, b = {}, {}
  for p in target:gmatch("[^/]+") do t[#t + 1] = p end
  for p in base:gmatch("[^/]+") do b[#b + 1] = p end
  local i = 1
  while i <= #t and i <= #b and t[i] == b[i] do i = i + 1 end
  local parts = {}
  for _ = i, #b do parts[#parts + 1] = ".." end
  for j = i, #t do parts[#parts + 1] = t[j] end
  return table.concat(parts, "/")
end

local script = PANDOC_SCRIPT_FILE
if script:sub(1, 1) ~= "/" then script = cwd .. "/" .. script end
local logo = relpath(pandoc.path.join({pandoc.path.directory(script), "wur.png"}), cwd)

local function field(m, key)
  local v = m[key]
  if v == nil then return "" end
  return pandoc.utils.stringify(v)
end

local function list(m, key)
  local v = m[key]
  if v == nil then return "" end
  if pandoc.utils.type(v) ~= "List" then return pandoc.utils.stringify(v) end
  local out = {}
  for _, item in ipairs(v) do
    local s = item.name or item
    table.insert(out, pandoc.utils.stringify(s))
  end
  return table.concat(out, ", ")
end

local function line(s, style)
  local p = s == "" and pandoc.Para({}) or pandoc.Para({pandoc.Str(s)})
  if style then
    return pandoc.Div({p}, pandoc.Attr("", {}, {["custom-style"] = style}))
  end
  return p
end

local function grid(rows, widths)
  local aligns = {}
  for i = 1, #widths do aligns[i] = pandoc.AlignDefault end
  return pandoc.utils.from_simple_table(pandoc.SimpleTable({}, aligns, widths, {}, rows))
end

-- two-column label/value table; rows with an empty value are dropped
local function fields(rows)
  local g = {}
  for _, r in ipairs(rows) do
    if r[2] ~= "" then g[#g + 1] = {{line(r[1])}, {line(r[2])}} end
  end
  if #g == 0 then return nil end
  return grid(g, {0.35, 0.65})
end

local function rule() return pandoc.HorizontalRule() end

local function spacer(twips)
  return pandoc.RawBlock("openxml", string.format(
    '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="%d" w:lineRule="exact"/></w:pPr></w:p>', twips))
end

local function pagebreak()
  return pandoc.RawBlock("openxml", '<w:p><w:r><w:br w:type="page"/></w:r></w:p>')
end

local function append(out, blocks)
  for _, b in ipairs(blocks) do out[#out + 1] = b end
end

local function nonempty(values)
  local out = {}
  for _, v in ipairs(values) do
    if v ~= "" then out[#out + 1] = v end
  end
  return out
end

local function join(sep, values)
  return table.concat(nonempty(values), sep)
end

local function cover(m)
  local b = {}
  local function add(x) b[#b + 1] = x end
  local function title_block()
    if field(m, "title") ~= "" then add(line(field(m, "title"), "Title")) end
    if field(m, "subtitle") ~= "" then add(line(field(m, "subtitle"), "Subtitle")) end
    add(line(""))
    local authors = list(m, "author")
    if authors ~= "" then add(line("Author(s): " .. authors)) end
    if field(m, "institute_1") ~= "" then add(line(field(m, "institute_1"))) end
    if field(m, "institute_2") ~= "" then add(line(field(m, "institute_2"))) end
    add(line(""))
  end
  local image = field(m, "cover_image")
  if image ~= "" then
    add(pandoc.Div({pandoc.Para({pandoc.Image({}, image, "", pandoc.Attr("", {}, {width = "16.5cm"}))})},
      pandoc.Attr("", {}, {["custom-style"] = "Compact"})))
    add(spacer(600))
    title_block()
    add(pagebreak())
  end
  title_block()
  local bas = field(m, "bas_code")
  if bas ~= "" then
    add(line("This research project was carried out by Wageningen Marine Research and subsidized by the Ministry of Agriculture, Fisheries, Food Security and Nature for the purposes of Policy Support Research Theme '"
      .. field(m, "theme") .. "' (project no. " .. bas .. ")."))
  end
  add(spacer(4500))
  add(line("Wageningen Marine Research"))
  local place_date = join(", ", {field(m, "place"), join(" ", {field(m, "month"), field(m, "year")})})
  if place_date ~= "" then add(line(place_date)) end
  add(rule())
  add(spacer(1000))
  local conf = field(m, "confidential")
  if conf ~= "" then add(line("CONFIDENTIAL  " .. conf)) end
  local pubdate = field(m, "publication_date")
  if pubdate == "" then pubdate = field(m, "date_cover") ~= "" and field(m, "date_cover") or field(m, "date") end
  if pubdate ~= "" then add(line("Publication date: " .. pubdate)) end
  local report = field(m, "report_number")
  if report ~= "" then
    add(pandoc.Div({pandoc.Para({
      pandoc.Str("Wageningen Marine Research report "),
      pandoc.Span({pandoc.Str(report)}, pandoc.Attr("I_Rapportnummer"))
    })}))
  end
  if field(m, "funding") ~= "" then add(line(field(m, "funding"))) end
  add(spacer(1200))
  add(rule())
  add(pandoc.Div({pandoc.Para({pandoc.Image({}, logo, "", pandoc.Attr("", {}, {width = "5.5cm"})), pandoc.Space()})},
    pandoc.Attr("", {}, {["custom-style"] = "Compact"})))
  add(rule())
  add(pagebreak())
  return b
end

local function colophon(m)
  local b = {}
  local function add(x) b[#b + 1] = x end
  local function block(g)
    if g then add(g); add(line("")) end
  end
  local report = field(m, "report_number")
  add(line(join(", ", {field(m, "place"), "Wageningen Marine Research",
    report ~= "" and ("Wageningen Marine Research report " .. report) or ""})))
  local counts = {}
  if field(m, "pages") ~= "" then counts[#counts + 1] = field(m, "pages") .. " pp." end
  if field(m, "n_tables") ~= "" then counts[#counts + 1] = "number of tables " .. field(m, "n_tables") end
  if field(m, "n_references") ~= "" then counts[#counts + 1] = "number of ref. " .. field(m, "n_references") end
  if #counts > 0 then add(line(table.concat(counts, "; "))) end
  add(line(""))
  local keywords = list(m, "keywords")
  if keywords ~= "" then add(line("Keywords: " .. keywords)); add(line("")) end
  block(fields({
    {"Name", field(m, "student_name")},
    {"Students registration number", field(m, "student_number")},
    {"Programme", field(m, "study_program")},
    {"Specialisation", field(m, "study_spec")},
    {"Department", field(m, "university_dept")},
    {"Supervisors", field(m, "supervisors")},
    {"Place", field(m, "wmr_dept_loc")},
    {"Date", field(m, "date_cover") ~= "" and field(m, "date_cover") or field(m, "date")}
  }))
  block(fields({
    {"Client", field(m, "client")},
    {"Attn.:", field(m, "client_attn")},
    {"Address", field(m, "client_address")},
    {"Zipcode, place", join(" ", {field(m, "client_zipcode"), field(m, "client_place")})},
    {"BAS code (applied to projects funded by the Ministry of LVVN)", field(m, "bas_code")}
  }))
  if field(m, "doi") ~= "" then add(line("This report can be downloaded for free from " .. field(m, "doi"))) end
  add(line("Wageningen Marine Research provides no printed copies of reports"))
  add(line(""))
  add(line("Wageningen Marine Research is ISO 9001:2015 certified."))
  if field(m, "photographer") ~= "" then add(line("Photo cover: " .. field(m, "photographer"))) end
  add(line(""))
  if field(m, "funding") ~= "" then add(line(field(m, "funding"))) end
  add(line("© " .. (field(m, "copyright_year") ~= "" and field(m, "copyright_year") .. " " or "") .. "Wageningen Marine Research"))
  add(grid({{
    {line("Wageningen Marine Research, an institute within the legal entity Stichting Wageningen Research (a foundation under Dutch private law) represented by Drs.ir. M.T. van Manen, Director Operations"),
     line("KvK nr. 09098104,"),
     line("WMR BTW nr. NL 8113.83.696.B16."),
     line("Code BIC/SWIFT address: RABONL2U"),
     line("IBAN code: NL 73 RABO 0373599285")},
    {line("Wageningen Marine Research accepts no liability for consequential damage, nor for damage resulting from applications of the results of work or other data obtained from Wageningen Marine Research. Client indemnifies Wageningen Marine Research from claims of third parties in connection with this application."),
     line("All rights reserved. No part of this publication may be reproduced and / or published, photocopied or used in any other way without the written permission of the publisher or author.")}
  }}, {0.5, 0.5}))
  if field(m, "disclaimer_nl") ~= "" then add(line(field(m, "disclaimer_nl"))) end
  add(line(""))
  add(line(field(m, "template_code") ~= "" and field(m, "template_code") or "A_4_3_1-V14.2"))
  add(pagebreak())
  return b
end

local function contents()
  local toc = '<w:p><w:r><w:fldChar w:fldCharType="begin" w:dirty="true"/></w:r>'
    .. '<w:r><w:instrText xml:space="preserve"> TOC \\o "1-3" \\h \\z \\u </w:instrText></w:r>'
    .. '<w:r><w:fldChar w:fldCharType="separate"/></w:r>'
    .. '<w:r><w:t>Right-click and choose Update Field to build the contents.</w:t></w:r>'
    .. '<w:r><w:fldChar w:fldCharType="end"/></w:r></w:p>'
  return {line("Contents"), pandoc.RawBlock("openxml", toc), pagebreak()}
end

local function xml_escape(s)
  s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
  return s
end

local function heading_unnumbered(text, level)
  return pandoc.RawBlock("openxml", string.format(
    '<w:p><w:pPr><w:pStyle w:val="Heading%d"/><w:numPr><w:ilvl w:val="0"/><w:numId w:val="0"/></w:numPr></w:pPr><w:r><w:t xml:space="preserve">%s</w:t></w:r></w:p>',
    level or 1, xml_escape(text)))
end

local function summary(m)
  local b = {}
  local v = m.abstract
  if v == nil then return b end
  if pandoc.utils.type(v) == "Blocks" then
    for _, x in ipairs(v) do b[#b + 1] = x end
  else
    b[1] = pandoc.Para(v)
  end
  table.insert(b, 1, heading_unnumbered("Summary"))
  table.insert(b, pagebreak())
  return b
end

local function quality(m)
  local b = {}
  local function add(x) b[#b + 1] = x end
  add(pandoc.Header(1, {pandoc.Str("Quality Assurance")}))
  add(line("Wageningen Marine Research utilises an ISO 9001:2015 certified quality management system. The organisation has been certified since 27 February 2001. The certification was issued by DNV."))
  if field(m, "qa_text") ~= "" then
    add(line(field(m, "qa_text")))
  end
  if field(m, "lab_accreditation") == "true" then
    add(line("The Chemical and Benthos laboratory has an EN-ISO/IEC 17025:2017 accreditation for test laboratories with number L097. This accreditation has been granted by the Dutch Accreditation Council. As a result, the Chemical and Benthos laboratory has demonstrated its ability to provide valid results in a technically competent manner and to work in accordance with the ISO17025 standard. The scope (L097) of de accredited analytical methods can be found at the website of the Council for Accreditation (www.rva.nl)."))
    add(line("On the basis of this accreditation, the quality characteristic Q is awarded to the results of those components which are incorporated in the scope, provided they comply with all quality requirements. The quality characteristic Q is stated in the tables with the original research results."))
    add(line("The quality of the test methods is ensured in various ways. The accuracy of the analysis is regularly assessed by participation in proficiency tests."))
    add(line("In addition, a first-level control is performed for each series of measurements."))
    add(line("If desired, information regarding the performance characteristics of the analytical methods is available."))
    add(line("If the quality cannot be guaranteed, appropriate measures are taken."))
  end
  return b
end

local function signoff(m, role)
  local b = {}
  local name = field(m, role .. "_name")
  if name == "" then return b end
  b[#b + 1] = line("Approved: " .. name)
  if field(m, role .. "_function") ~= "" then b[#b + 1] = line(field(m, role .. "_function")) end
  b[#b + 1] = line("Signature: use of digital signature only after demonstrable PERMISSION of the person himself")
  if field(m, role .. "_date") ~= "" then b[#b + 1] = line("Date: " .. field(m, role .. "_date")) end
  return b
end

local function justification(m)
  local b = {}
  local function add(x) b[#b + 1] = x end
  add(heading_unnumbered("Justification"))
  if field(m, "report_number") ~= "" then add(line("Report " .. field(m, "report_number"))) end
  if field(m, "project_number") ~= "" then add(line("Project Number: " .. field(m, "project_number"))) end
  add(line("The scientific quality of this report has been peer reviewed by a colleague scientist and a member of the Management Team of Wageningen Marine Research"))
  local reviewer = signoff(m, "reviewer")
  for _, x in ipairs(reviewer) do add(x) end
  local approver = signoff(m, "approver")
  if #reviewer > 0 and #approver > 0 then add(line("")) end
  for _, x in ipairs(approver) do add(x) end
  return b
end

local function back_cover(m)
  local b = {}
  local function add(x) b[#b + 1] = x end
  add(pagebreak())
  add(line("Wageningen Marine Research"))
  add(line("T +31 (0)317 48 70 00"))
  add(line("E marine-research@wur.nl"))
  add(line("www.wur.nl/marine-research"))
  add(line(""))
  add(line("Visitors’adress"))
  add(line("• Ankerpark 27 1781 AG Den Helder"))
  add(line("• Korringaweg 7, 4401 NT Yerseke"))
  add(line("• Haringkade 1, 1976 CP IJmuiden"))
  if field(m, "back_text") ~= "" then
    add(line(""))
    add(line(field(m, "back_text")))
  end
  return b
end

local function figure_div(blocks)
  return pandoc.Div(blocks, pandoc.Attr('', {}, {['custom-style'] = 'Figure'}))
end

-- Figures: image centred in 'Captioned Figure' (width from out-width), caption
-- below in 'Image Caption'
function Figure(f)
  local img = {}
  for _, b in ipairs(f.content) do
    if b.t == "Plain" or b.t == "Para" then
      for _, i in ipairs(b.content) do img[#img + 1] = i end
    end
  end
  local out = {pandoc.Div({pandoc.Para(img)},
    pandoc.Attr('', {}, {['custom-style'] = 'Captioned Figure'}))}
  local cap = {}
  for _, b in ipairs(f.caption.long) do
    if b.t == "Plain" or b.t == "Para" then cap[#cap + 1] = pandoc.Para(b.content) end
  end
  if #cap > 0 then
    out[#out + 1] = pandoc.Div(cap, pandoc.Attr('', {}, {['custom-style'] = 'Image Caption'}))
  end
  return out
end

function Para(p)
  if #p.content == 1 and p.content[1].t == 'Math' and p.content[1].mathtype == 'DisplayMath' then
    return pandoc.Div({p}, pandoc.Attr('', {}, {['custom-style'] = 'Equation'}))
  end
  if #p.content == 1 and p.content[1].t == 'Image' then
    return figure_div({p})
  end
end

-- Acronyms set upright in maths: \ssb is SSB, \sbmsy is SB_{MSY}, and so on.
local math_macros = {
  sb = "\\mathrm{SB}", ssb = "\\mathrm{SSB}", sbmsy = "\\mathrm{SB}_{\\mathrm{MSY}}",
  vb = "\\mathrm{VB}", msy = "\\mathrm{MSY}", fmsy = "\\mathrm{F}_{\\mathrm{MSY}}",
  umsy = "\\mathrm{UMSY}", sel = "\\mathrm{Sel}", mat = "\\mathrm{Mat}",
  hr = "\\mathrm{HR}", fcb = "\\mathrm{FCB}", fn = "\\mathrm{FN}",
  cpue = "\\mathrm{CPUE}", iacc = "\\mathrm{IACC}",
}

function Math(el)
  for name, def in pairs(math_macros) do
    el.text = el.text:gsub("\\" .. name .. "%f[^%a]", def)
  end
  return el
end

local function is_annex(b)
  return b.t == "Header" and b.level == 1
    and pandoc.utils.stringify(b.content):match("^Annex%s") ~= nil
end

-- Annex headings are unnumbered (as Summary and Justification); other headings
-- in the annexes keep their level but are unnumbered too
local function annexes(blocks)
  local out = {}
  for _, b in ipairs(blocks) do
    if b.t == "Header" then
      out[#out + 1] = heading_unnumbered(pandoc.utils.stringify(b.content), b.level)
    else
      out[#out + 1] = b
    end
  end
  return out
end

function Pandoc(doc)
  local m = {}
  for k, v in pairs(doc.meta) do m[k] = v end
  for _, k in ipairs({"title", "subtitle", "author", "date", "abstract"}) do doc.meta[k] = nil end

  -- bibliography (citeproc Div 'refs') and any '# References' section go after
  -- the body, before Quality Assurance; '# Annex ...' sections and everything
  -- after the first one go after Justification
  local body, refs, annex, in_refs, in_annex = {}, {}, {}, false, false
  for _, b in ipairs(doc.blocks) do
    if in_annex or is_annex(b) then
      in_annex = true
      annex[#annex + 1] = b
    else
      if b.t == "Header" and b.level == 1 then
        in_refs = pandoc.utils.stringify(b.content) == "References"
      end
      if in_refs then
        refs[#refs + 1] = b
      elseif b.t == "Div" and b.identifier == "refs" then
        refs[#refs + 1] = b
      else
        body[#body + 1] = b
      end
    end
  end
  -- citeproc fills an empty Div with id 'refs' in place; without one it appends
  -- the list at the end of the document
  if #refs == 0 and doc.meta.bibliography then
    refs = {heading_unnumbered("References"), pandoc.Div({}, pandoc.Attr("refs"))}
  end

  local out = {}
  append(out, cover(m))
  append(out, colophon(m))
  append(out, contents())
  append(out, summary(m))
  append(out, body)
  append(out, refs)
  append(out, quality(m))
  append(out, justification(m))
  append(out, annexes(annex))
  append(out, back_cover(m))
  doc.blocks = out
  return doc
end
