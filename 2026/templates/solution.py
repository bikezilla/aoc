import sys

EXAMPLE = """
SMALL
INPUT
GOES
HERE
"""

stdin = "" if sys.stdin.isatty() else sys.stdin.read()
input = (stdin if stdin.strip() else EXAMPLE).removeprefix("\n").splitlines()

result = input

print(result)
