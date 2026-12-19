#!/bin/bash
set -euo pipefail
shopt -s nullglob

# Check for correct number of arguments
if [ "$#" -eq 2 ]; then
  DIR="."
  FIND="$1"
  REPLACE="$2"
elif [ "$#" -eq 3 ]; then
  DIR="$1"
  FIND="$2"
  REPLACE="$3"
else
  echo "Usage: $0 [DIRECTORY] FIND_TEXT REPLACE_TEXT" >&2
  exit 1
fi

if [ -z "$FIND" ]; then
  echo "Error: FIND_TEXT must not be empty." >&2
  exit 1
fi

# Check if directory exists
if [ ! -d "$DIR" ]; then
  echo "Error: '$DIR' is not a directory." >&2
  exit 1
fi

FILES=("$DIR"/*.docx)
if [ "${#FILES[@]}" -eq 0 ]; then
  echo "No .docx files found in '$DIR'."
  exit 0
fi

python3 - "$FIND" "$REPLACE" "${FILES[@]}" <<'PY'
import os
import re
import shutil
import sys
import tempfile
import zipfile
from xml.sax.saxutils import escape, unescape

find_text = sys.argv[1]
replace_text = sys.argv[2]
files = sys.argv[3:]

text_node_re = re.compile(r'<w:t(\s[^>]*)?>([^<]*)</w:t>')
xml_entities = {"&quot;": '"', "&apos;": "'"}


def replace_node(match):
    attrs = match.group(1) or ""
    raw_text = match.group(2)
    text = unescape(raw_text, xml_entities)
    if find_text not in text:
        return match.group(0)
    replaced = text.replace(find_text, replace_text)
    if (replaced[:1].isspace() or replaced[-1:].isspace()) and "xml:space=" not in attrs:
        attrs += ' xml:space="preserve"'
    return f"<w:t{attrs}>{escape(replaced)}</w:t>"


for path in files:
    abs_path = os.path.abspath(path)
    if not os.path.isfile(abs_path):
        continue
    print(f"Processing {path}...")
    with zipfile.ZipFile(abs_path, "r") as zin:
        if "word/document.xml" not in zin.namelist():
            print(f"Warning: skipping '{path}' (missing word/document.xml).", file=sys.stderr)
            continue
        orig_xml = zin.read("word/document.xml").decode("utf-8")
        new_xml = text_node_re.sub(replace_node, orig_xml)
        if new_xml == orig_xml:
            continue

        fd, tmp_path = tempfile.mkstemp(
            dir=os.path.dirname(abs_path),
            prefix=".docx_tmp_",
            suffix=".docx",
        )
        os.close(fd)
        try:
            with zipfile.ZipFile(tmp_path, "w") as zout:
                for info in zin.infolist():
                    data = (
                        new_xml.encode("utf-8")
                        if info.filename == "word/document.xml"
                        else zin.read(info.filename)
                    )
                    out_info = zipfile.ZipInfo(
                        filename=info.filename,
                        date_time=info.date_time,
                    )
                    out_info.compress_type = info.compress_type
                    out_info.external_attr = info.external_attr
                    out_info.comment = info.comment
                    out_info.extra = info.extra
                    zout.writestr(out_info, data, compress_type=info.compress_type)
            shutil.copymode(abs_path, tmp_path)
            os.replace(tmp_path, abs_path)
        except Exception:
            if os.path.exists(tmp_path):
                os.unlink(tmp_path)
            raise
PY

echo "Done!"

# Source https://unix.stackexchange.com/questions/316891/how-to-replace-a-word-inside-a-docx-file-using-linux-command-line
# Source https://chatgpt.com/share/67697448-557c-8010-b8e5-43f19b2e3f55