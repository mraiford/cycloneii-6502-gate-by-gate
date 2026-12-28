"""File commands that work the same on every system, for the Makefiles.

    fs.py cat FILE...           write the files to the screen
    fs.py head N FILE           write the first N lines of FILE
    fs.py tail-bytes N FILE OUT write the last N bytes of FILE into OUT
    fs.py copy SOURCE DEST      copy a file (DEST may be a folder)
"""
import shutil
import sys


def main(args):
    command = args[0]
    if command == "cat":
        for name in args[1:]:
            with open(name, encoding="utf-8", errors="replace") as f:
                sys.stdout.write(f.read())
    elif command == "head":
        with open(args[2], encoding="utf-8", errors="replace") as f:
            for _, line in zip(range(int(args[1])), f):
                sys.stdout.write(line)
    elif command == "tail-bytes":
        with open(args[2], "rb") as f:
            data = f.read()
        with open(args[3], "wb") as f:
            f.write(data[-int(args[1]):])
    elif command == "copy":
        shutil.copy(args[1], args[2])
    else:
        sys.exit("fs.py: unknown command " + command)


main(sys.argv[1:])
