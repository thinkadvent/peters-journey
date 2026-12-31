#!/bin/zsh
set -eu
cd "${0:A:h:h}"
exec python3 - <<'PY'
from pathlib import Path
from subprocess import run, PIPE, STDOUT, TimeoutExpired
import fcntl, re, sys
Path(".engine").mkdir(exist_ok=True)
lock=open(".engine/check.lock","a")
try: fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
except BlockingIOError: sys.exit("本工作区已有测试运行")

tests = sorted(Path('game/tests').glob('*.gd'))
if not tests:
    sys.exit('No test scripts')
failed = []
for test in tests:
    print('Testing',test,flush=True)
    try:
        result = run(['./启动彼得之路.command','--script','res://tests/'+test.name],
                     stdout=PIPE,stderr=STDOUT,text=True,timeout=90 if test.stem=="campaign" else 40)
    except TimeoutExpired as error:
        print('TIMEOUT',error.stdout)
        failed.append(test.name)
        continue
    print(result.stdout,flush=True)
    if (result.returncode or 'ERROR:' in result.stdout or
            not re.search(r'^PASS\b',result.stdout,re.M)):
        failed.append(test.name)
if failed:
    sys.exit('Failed: ' + ', '.join(failed))
print('PASS',len(tests),'scripts')
PY
