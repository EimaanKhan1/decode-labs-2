#!/usr/bin/env python3
"""Print Task 2 plan file to stdout."""
import sys
from pathlib import Path

PLAN_PATH = Path(__file__).with_name('task2_plan.txt')

def main():
    if not PLAN_PATH.exists():
        print(f"Plan file not found: {PLAN_PATH}", file=sys.stderr)
        sys.exit(1)
    print(PLAN_PATH.read_text())

if __name__ == '__main__':
    main()
