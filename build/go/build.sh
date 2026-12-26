#!/bin/bash
# Go's own compiler and linker as WebAssembly: build.sh OUT. Needs an official Go (made with 1.27.5).
# The copy of the source loses the other processors: only the wasm part is of use here.
set -e
OUT=${1:-/work/go}; mkdir -p $OUT; cd $OUT; rm -rf goroot; cp -r "$(go env GOROOT)" goroot; HERE=$(dirname "$(readlink -f "$0")")
python3 -I - <<'P'
import re
p='goroot/src/cmd/compile/main.go'; s=open(p).read()
s=re.sub(r'\t"cmd/compile/internal/(amd64|arm|arm64|loong64|mips|mips64|ppc64|riscv64|s390x|x86)"\n','',s)
s=re.sub(r'\t"[a-z0-9]+": +(?!wasm)\w+\.Init,\n','',s); open(p,'w').write(s)
p='goroot/src/cmd/link/main.go'; s=open(p).read()
s=re.sub(r'\t"cmd/link/internal/(amd64|arm|arm64|loong64|mips|mips64|ppc64|riscv64|s390x|x86)"\n','',s)
s=re.sub(r'\tcase (?!"wasm")[^\n]*:\n\t\tarch, theArch = \w+\.Init\(\)\n','',s); open(p,'w').write(s)
p='goroot/src/cmd/compile/internal/ssa/config.go'; s=open(p).read()
i=s.index('\tswitch arch {\n'); j=s.index('\tcase "wasm":\n',i); open(p,'w').write(s[:i]+'\tswitch arch {\n'+s[j:])
P
export GOROOT=$OUT/goroot
for t in compile link; do GOOS=wasip1 GOARCH=wasm goroot/bin/go build -trimpath -ldflags="-s -w" -o $t.wasm cmd/$t; done
bash "$HERE/pk.sh"
