#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Verify SALARY.EXE output against the expected values."""
import os

OUT = "/mnt/d/myassembly/SAL10/OUT.TXT"
years = list(range(1975, 1996))
incomes = [16,22,382,1356,2390,8000,16000,24486,50065,97479,140417,197514,
           345980,590827,803530,1183000,1843000,2759000,3753000,4649000,5937000]
employees = [3,7,9,13,28,38,130,220,476,778,1001,1442,2258,2793,4037,5635,8226,
             11542,14430,15257,17800]
expected = [(str(y), str(i), str(e), str(i // e)) for y, i, e in zip(years, incomes, employees)]

got = []
with open(OUT, "rb") as f:
    for line in f.read().decode("cp437").splitlines():
        parts = line.split()
        if len(parts) == 4:
            got.append(tuple(parts))

ok = True
for idx, (g, e) in enumerate(zip(got, expected), 1):
    if g != e:
        ok = False
        print(f"ROW {idx}: got={g}, expected={e}")
if len(got) != len(expected):
    ok = False
    print(f"row count: got={len(got)}, expected={len(expected)}")
print("OK" if ok else "FAIL")
