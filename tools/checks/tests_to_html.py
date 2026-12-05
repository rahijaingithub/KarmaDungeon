"""Turns GUT's JUnit XML into a plain page listing every test and its result.

Build step 1 (TECHNICAL_DESIGN.md section 9): "A page listing every test and its pass".
Run: python tools/checks/tests_to_html.py <results.xml> <out.html>
"""
import html, sys
import xml.etree.ElementTree as ET

src, out = sys.argv[1], sys.argv[2]
root = ET.parse(src).getroot()
rows, total, failed = [], 0, 0
for suite in root.iter('testsuite'):
    rows.append('<tr class="file"><td colspan="2">%s</td></tr>' % html.escape(suite.get('name', '')))
    for case in suite.iter('testcase'):
        total += 1
        bad = case.find('failure') is not None or case.find('error') is not None
        failed += bad
        name = case.get('name', '').replace('test_', '', 1).replace('_', ' ')
        rows.append('<tr><td>%s</td><td class="%s">%s</td></tr>' % (html.escape(name), 'bad' if bad else 'ok', 'failed' if bad else 'passed'))
page = '''<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Karma Dungeon tests</title><style>
body{font-family:Segoe UI,Verdana,sans-serif;background:#171b3a;color:#fff6e4;margin:16px}
h1{color:#ffe9a8;font-size:24px} table{border-collapse:collapse;width:100%%;max-width:900px}
td{padding:5px 8px;border-bottom:1px solid #2e3466;font-size:15px} tr.file td{color:#b9a2ff;font-weight:700;padding-top:16px}
td.ok{color:#7dffb0} td.bad{color:#ff8f8f;font-weight:700}
</style></head><body><h1>Karma Dungeon: every automatic test</h1>
<p>%d tests, %d passed, %d failed. Made by GitHub when it built this version of the link.
Test names start with the build-list number they check (for example "req fight 05").</p>
<table>%s</table></body></html>''' % (total, total - failed, failed, '\n'.join(rows))
open(out, 'w', encoding='utf-8').write(page)
print('%d tests written to %s' % (total, out))
