#!/bin/bash
set -euo pipefail

[[ -f iokit/IOKit/IORPC.h ]] || exit 0

python3 - <<'PY'
from pathlib import Path
import re

p = Path("iokit/IOKit/IORPC.h")
text = p.read_text()
if "kernelContent" in text:
    print("0000-xcode16-iorpc: kernelContent already present")
    raise SystemExit(0)

m = re.search(r"(struct\s+IORPC\s*\{[^}]*?)(\n\}\s*;)", text, re.DOTALL)
if not m:
    raise SystemExit("0000-xcode16-iorpc: struct IORPC not found")

insert = "\n#ifdef KERNEL\n\tstruct IORPCMessage * kernelContent;\n#endif"
new_text = text[:m.end(1)] + insert + text[m.end(1):]
p.write_text(new_text)
print("0000-xcode16-iorpc: added kernelContent to struct IORPC")
PY
