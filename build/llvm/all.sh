# The whole link: the whole-program step, stopped before its machine code step (too much memory), then gen.sh.
cd /work/llvm; rm -f llvm.wasm.*; sh link.sh > link.log 2>&1 & 
while ! ls llvm.wasm.3.5.precodegen.bc >/dev/null 2>&1; do sleep 2; grep -q LINKED link.log && exit 1; done
sleep 12; pkill -f 'wasm-ld.*llvm/llvm.wasm'; wait; rm -f llvm.wasm.*.preopt.bc llvm.wasm.*.internalize.bc llvm.wasm.*.opt.bc
sh gen.sh > gen.log 2>&1
