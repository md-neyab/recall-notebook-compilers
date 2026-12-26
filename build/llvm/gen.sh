# After link.sh's whole-program step: machine code of the four parts, two at a time (memory).
cd /work/llvm; W=/work/dl/wsdk
rm -f part*.o
gen() { $W/bin/clang --target=wasm32-wasip1 -mcpu=lime1 -O2 -Xclang -disable-llvm-passes -c llvm.wasm.$1.5.precodegen.bc -o part$1.o; echo part $1 $?; }
gen 0 & gen 1 & wait; gen 2 & gen 3 & wait
$W/bin/clang++ --target=wasm32-wasip1 --sysroot $W/share/wasi-sysroot -mcpu=lime1 -nostartfiles -o llvm.wasm part0.o part1.o part2.o part3.o nodl.o -lwasi-emulated-mman -Wl,--max-memory=1610612736 -Wl,-z,stack-size=8388608,--stack-first -Wl,--strip-all -Wl,--gc-sections -Wl,-O2
echo LINKED $?
