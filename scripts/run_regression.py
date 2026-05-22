#!/usr/bin/env python3
"""Regression runner for EX-Stage ALU UVM testbench."""
import subprocess, re, sys, os

TESTS = ["alu_base_test", "alu_overflow_test", "alu_opcode_test"]
SEEDS = [1, 42, 9999]

def run_test(test, seed):
    cmd = f"./simv +UVM_TESTNAME={test} +ntb_random_seed={seed}"
    result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    passed = "UVM_ERROR :    0" in result.stdout and "TEST FAILED" not in result.stdout
    return passed, result.stdout

def main():
    results = []
    for test in TESTS:
        for seed in SEEDS:
            passed, log = run_test(test, seed)
            status = "PASS" if passed else "FAIL"
            results.append((test, seed, status))
            print(f"[{status}] {test} seed={seed}")

    fails = [r for r in results if r[2] == "FAIL"]
    print(f"\n{'='*50}")
    print(f"Total: {len(results)} | Pass: {len(results)-len(fails)} | Fail: {len(fails)}")
    if fails:
        print("Failed tests:")
        for t, s, _ in fails:
            print(f"  {t} seed={s}")
        sys.exit(1)

if __name__ == "__main__":
    main()
