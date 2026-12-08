#!/usr/bin/env python3
"""Exercise constructor-only Modern spelling through a built native compiler.

Usage: python tests/ml2_native_constructors.py /absolute/path/to/mlc
"""
from pathlib import Path
import subprocess
import sys
import tempfile

REPO = Path(__file__).resolve().parents[1]
COMPILER = Path(sys.argv[1]).resolve()
COMPILER_COMMAND = [sys.executable, str(COMPILER)] if COMPILER.suffix == ".py" else [str(COMPILER)]
CASES = [
    ("direct", 'struct T { int x; } print(new T(4).x);', "4\n"),
    ("namespace", 'namespace N { struct T { int x; } } print(new N.T(4).x);', "4\n"),
    ("class", 'class T { int x=4; } print(new T().x);', "4\n"),
    ("method", 'struct T { int x; static dynamic make() { return new T(4); } } print(T.make().x);', "4\n"),
    ("default", 'struct T { int x; } dynamic f(dynamic T = new T(4)){return T;} print(f().x);', "4\n"),
    ("global", 'struct T { int x; } dynamic f(){global T; return new T(4);} print(f().x);', "4\n"),
    ("escaped", 'struct @new { int x; } print(new @new(4).x);', "4\n"),
    ("mixed_import", 'import "library.ml" as lib; print(new lib.T(4).x);', "4\n"),
    ("modern_import", 'import "library.ml2" as lib; print(new lib.T(4).x);', "4\n"),
    ("function", 'dynamic f(){return 1;} print(new f());', None),
    ("builtin", 'print(new len([1]));', None),
    ("unused", 'dynamic f(){return 1;} dynamic unused(){return new f();} print(1);', None),
    ("dead_branch", 'dynamic f(){return 1;} if(false){x=new f();} print(1);', None),
    ("short_circuit", 'dynamic f(){return 1;} x=false && new f(); print(1);', None),
    ("parameter", 'struct T { int x; } dynamic f(dynamic T){return new T(4);} print(1);', None),
    ("local", 'struct T { int x; } dynamic f(){dynamic T=1;return new T(4);} print(1);', None),
    ("captured", 'struct T { int x; } dynamic outer(dynamic T){dynamic inner(){return new T(4);} return inner();} print(1);', None),
    ("loop", 'struct T { int x; } for(T in 1..=1){print(new T(4));}', None),
    ("import_shadow", 'import "library.ml2" as lib; dynamic f(dynamic lib){return new lib.T(4);} print(1);', None),
    ("interface", 'interface I { int read(); } new I();', None),
]
with tempfile.TemporaryDirectory(prefix="minilang_native_new_") as directory:
    work = Path(directory)
    (work / "library.ml").write_text("package fixture\nstruct T\nx as int\nend struct\n")
    (work / "library.ml2").write_text("package fixture; struct T { int x; }\n")
    for name, source, expected in CASES:
        src = work / (name + ".ml2")
        output = work / name
        src.write_text(source)
        built = subprocess.run(COMPILER_COMMAND + [str(src), str(output), "-I", str(REPO),
                                "--target", "linux-x64", "--no-object-pipeline"],
                               capture_output=True, text=True, timeout=120)
        diagnostic = built.stdout + built.stderr
        if expected is None:
            assert built.returncode != 0 and "'new' requires" in diagnostic, (name, built.returncode, diagnostic)
        else:
            assert built.returncode == 0, (name, diagnostic)
            output.chmod(0o755)
            ran = subprocess.run([str(output)], capture_output=True, text=True, timeout=30)
            assert ran.returncode == 0 and ran.stdout == expected, (name, ran.returncode, ran.stdout, ran.stderr)
        print("PASS", name)
print(f"{len(CASES)} native constructor checks passed")
