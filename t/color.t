#!/bin/sh

# SPDX-License-Identifier: MIT

set -e -u

cd "${0%/*}/.."

python3 - <<'PY'
import os
import sys
from contextlib import redirect_stdout
from io import StringIO

from lib import cli

# Print the query line without starting a pager or contacting the server.
os.environ['PAGER'] = 'cat'
cli.wget_events = lambda url: ()

cases = [
    # NO_COLOR, tty, arguments, expected color
    (None, True, [], True),
    ('', True, [], True),
    ('1', True, [], False),
    ('0', True, [], False),
    (None, False, [], False),
    ('1', False, ['--color=always'], True),
    ('1', True, ['--color=auto'], True),
    (None, True, ['--color=never'], False),
]
print(f'1..{len(cases)}')
for i, (value, tty, args, expected) in enumerate(cases, 1):
    if value is None:
        os.environ.pop('NO_COLOR', None)
    else:
        os.environ['NO_COLOR'] = value
    sys.argv = ['dcs-cli', *args, 'example']
    with redirect_stdout(StringIO()) as out:
        out.isatty = lambda: tty
        cli.xmain()
    text = out.getvalue()
    ok = 'example' in text and ('\x1b[' in text) == expected
    result = 'ok' if ok else 'not ok'
    print(f'{result} {i} - NO_COLOR={value!r}, tty={tty}, args={args}')
PY

# vim:ts=4 sts=4 sw=4 et ft=sh
