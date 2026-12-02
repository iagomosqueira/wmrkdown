#!/usr/bin/env python3
# build-reference.py - Builds the reference.docx used by the wmr-docx format.
# Starts from the WMR template: the body footer becomes the page footer
# ("PAGE van NUMPAGES | report number"), the first-page footer is left empty,
# and unused header/footer parts are dropped (pandoc copies every header and
# footer relationship, and its image ids then collide with them).
# Usage: python3 build-reference.py TEMPLATE.docx reference.docx

import re
import sys
import zipfile

PAGE_FOOTER = "footer4.xml"   # PAGE x van NUMPAGES | report number (REF I_Rapportnummer)
EMPTY_FOOTER = "footer3.xml"  # no text, used on the first page


def main(src, dst):
    with zipfile.ZipFile(src) as zin:
        doc = zin.read("word/document.xml").decode("utf8")
        rels = zin.read("word/_rels/document.xml.rels").decode("utf8")
        footer = zin.read("word/" + PAGE_FOOTER).decode("utf8")
        # English footer as in WMR reports: "N of N | Wageningen Marine Research Report"
        for old, new in (('<w:t xml:space="preserve">van </w:t>', '<w:t xml:space="preserve">of </w:t>'),
                         ('<w:t xml:space="preserve">Wageningen Marine Research report </w:t>',
                          '<w:t xml:space="preserve">Wageningen Marine Research Report </w:t>')):
            if footer.count(old) != 1:
                raise SystemExit("footer text not found: %s" % old)
            footer = footer.replace(old, new)

        doc, n = re.subn(r'<w:footerReference w:type="even" r:id="rId10"/>', "", doc)
        if n != 1:
            raise SystemExit("even footer reference not found")
        settings = zin.read("word/settings.xml").decode("utf8")
        settings = settings.replace("<w:evenAndOddHeaders/>", "")
        # Compact (tight lists, logo) and Equation inherit the exact 13pt line height
        # of Normal, which clips images and display maths; use single line spacing
        styles = zin.read("word/styles.xml").decode("utf8")
        for style_id in ("Compact", "Equation"):
            styles, n = re.subn(
                r'(<w:style [^>]*w:styleId="%s".*?<w:spacing )((?:(?!w:line=)[^>])*?)(/>)' % style_id,
                r'\1\2 w:line="240" w:lineRule="auto"\3', styles, count=1, flags=re.S)
            if n != 1:
                raise SystemExit("%s style not found" % style_id)

        rels = re.sub(r'(<Relationship Id="rId11"[^>]*Target=")[^"]+(")', r"\g<1>%s\g<2>" % PAGE_FOOTER, rels)
        rels = re.sub(r'(<Relationship Id="rId12"[^>]*Target=")[^"]+(")', r"\g<1>%s\g<2>" % EMPTY_FOOTER, rels)
        rels = re.sub(r'<Relationship Id="rId10"[^>]*/>', "", rels)

        sect = re.search(r"<w:sectPr.*?</w:sectPr>", doc, re.S).group(0)
        used = set(re.findall(r'r:id="(rId\d+)"', sect))

        def keep(m):
            rel = m.group(0)
            is_part = re.search(r'/(header|footer)"', rel)
            rid = re.search(r'Id="(rId\d+)"', rel).group(1)
            return rel if not is_part or rid in used else ""

        rels = re.sub(r"<Relationship [^>]*/>", keep, rels)

        with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as zout:
            for item in zin.infolist():
                data = zin.read(item.filename)
                if item.filename == "word/document.xml":
                    data = doc.encode("utf8")
                elif item.filename == "word/_rels/document.xml.rels":
                    data = rels.encode("utf8")
                elif item.filename == "word/" + PAGE_FOOTER:
                    data = footer.encode("utf8")
                elif item.filename == "word/settings.xml":
                    data = settings.encode("utf8")
                elif item.filename == "word/styles.xml":
                    data = styles.encode("utf8")
                zout.writestr(item, data)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
