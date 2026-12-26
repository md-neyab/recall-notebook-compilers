# Links the pack's compiler from the libraries of build2.sh.
cd /work/llvm/out; W=/work/dl/wsdk
FL="--target=wasm32-wasip1 --sysroot $W/share/wasi-sysroot -mcpu=lime1 -flto -Os"
INC="-D_WASI_EMULATED_MMAN -DNDEBUG -fno-exceptions -fno-rtti -std=c++17 -D__STDC_CONSTANT_MACROS -D__STDC_FORMAT_MACROS -D__STDC_LIMIT_MACROS -Iinclude -I/work/yllvm/llvm/include -Itools/clang/include -I/work/yllvm/clang/include -I/work/yllvm/lld/include"
$W/bin/clang++ $FL $INC -c /work/pc/build/c/main.cpp -o /work/llvm/main.o || exit 1
$W/bin/clang --target=wasm32-wasip1 -Os -c /work/pc/build/c/nodl.c -o /work/llvm/nodl.o || exit 1
L=$(for l in $(cat /work/llvm/libs.txt); do echo lib/lib$l.a; done)
$W/bin/clang++ $FL -o /work/llvm/llvm.wasm /work/llvm/main.o /work/llvm/nodl.o $L -lwasi-emulated-mman -Wl,--max-memory=1610612736 -Wl,-z,stack-size=8388608,--stack-first -Wl,--strip-all -Wl,--gc-sections -Wl,--lto-O2 -Wl,--lto-partitions=4 -Wl,--save-temps -Wl,-O2
echo LINKED $?
