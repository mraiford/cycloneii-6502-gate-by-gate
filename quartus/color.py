"""Copy stdin to stdout, coloring the PASS lines green and the FAIL / error lines red."""
import sys

GREEN, RED, RESET = "\033[32m", "\033[31m", "\033[0m"

for line in sys.stdin:
    text = line.rstrip("\r\n")
    # "# " is the prefix ModelSim puts in front of what a test bench displays.
    body = text[2:] if text.startswith("# ") else text
    if body.startswith("PASS"):
        text = GREEN + text + RESET
    elif body.startswith("FAIL") or "** Error" in text or "** Fatal" in text:
        text = RED + text + RESET
    print(text, flush=True)
