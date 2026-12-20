"""Prepare the data files of a hardware-sized simulation (make test-hw-NAME).

usage: hwdata.py OUTDIR FILE.hex...

For each 16,384-line ROM file, OUTDIR gets two files: FILE.hex folded as
quartus/build.tcl folds it for the chip (the first 2,048 bytes and the last
2,048), which is what the ROM reads, and full_FILE.hex, the original, for
the test benches that look at the program. Other files are copied as they are.
"""
import os
import shutil
import sys

out = sys.argv[1]
os.makedirs(out, exist_ok=True)
for path in sys.argv[2:]:
    name = os.path.basename(path)
    with open(path) as f:
        lines = f.read().split()
    if len(lines) == 16384:
        if any(int(b, 16) for b in lines[2048:-2048]):
            sys.exit("%s: the middle of the ROM is not zero, it cannot be folded" % path)
        folded = lines[:2048] + lines[-2048:]
        with open(os.path.join(out, name), "w") as f:
            f.write("\n".join(folded) + "\n")
        shutil.copyfile(path, os.path.join(out, "full_" + name))
    else:
        shutil.copyfile(path, os.path.join(out, name))
