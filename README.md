# Compilers in WebAssembly: C, C++, Go, Java

Files that a phone app downloads once, so that programs in C, C++, Go and Java can be compiled and run without internet, inside a WebView. Everything is WebAssembly or data for it. There is no native program in here.

The files are in the release [parts](../../releases/tag/parts). `files.json` lists every file with its size, its parts and their SHA-256. A part is a piece (8 MB at most) of a file packed with Brotli: put the parts of a file together in their order, then unpack. The name of a part is the start of its SHA-256, so a part never changes.

| Set | Download | Unpacked |
|---|---|---|
| C and C++ | 22.3 MB | 84.5 MB |
| Go | 11.9 MB | 77.8 MB |
| Java | 3.6 MB | 7.2 MB |

## Made from

| File | Source | Licence |
|---|---|---|
| c/llvm.wasm, c/cpp.box | [LLVM, clang, lld, libc++ 22.1.0](https://github.com/YoWASP/llvm-project), commit 97196c8eeb1d495fa43bb8af2fb26af5ef5b89fb, with `build/llvm/close.patch` | Apache 2 with LLVM exception |
| c/system.box | [wasi-libc](https://github.com/WebAssembly/wasi-libc) with musl, from wasi-sdk 29; clang's own headers | MIT, Apache 2 |
| go/* | [Go 1.27.5](https://github.com/golang/go), three files trimmed to the wasm part (`build/go/changed`) | BSD |
| java/compiler.wasm | javac of [OpenJDK 25u](https://github.com/openjdk/jdk25u), commit 6c48f4ed707bf0b15f9b6098de30db8aae6fa40f | GPL 2 with Classpath Exception |
| java/* | [TeaVM](https://github.com/konsoletyper/teavm), commit 7405c6a91aa7, and [teavm-javac](https://github.com/konsoletyper/teavm-javac), commit b89345ad7448, one file changed (`build/java/overlay`) | Apache 2 |
| java/* | [Rhino](https://github.com/mozilla/rhino), commit 8527ebbf6d0b | MPL 2 |
| java/* | [HPPC](https://github.com/carrotsearch/hppc), ASM, JZlib, Joda-Time, Unicode CLDR | see `licences` |

All licences are in `licences/`. How everything was made is in `build/`.

**Source of the Java compiler:** `java-compiler-source.tar.gz` in the same release holds the complete source of javac as used here, the changed files and the scripts that build it.

These are not official builds of LLVM, Go, OpenJDK or TeaVM, and those projects have nothing to do with them. No warranty.
