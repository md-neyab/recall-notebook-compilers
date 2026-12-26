set -e
. /work/java/build/env.sh; cd $B; CP=$(cat cp.txt)
mkdir -p dist
# 1. what javac knows of the Java library
java -cp jc/compiler:jc/worker:jar/javac.jar:$CP org.teavm.javac.StdlibConverter $B/dist/sdk.bin $B/jar/classlib.jar $B/jar/jso-core.jar $B/jar/jso-apis.jar $B/jc/emu
# 2. the library's own code for TeaVM
rm -rf rtlib; mkdir -p rtlib aux cldr; (cd rtlib; for j in classlib jso-core jso-apis; do jar xf $B/jar/$j.jar; done; rm -rf META-INF/MANIFEST.MF org/teavm/classlib/impl/unicode/cldr-json.zip org/teavm/classlib/impl/tz/tzdata*.zip)
(cd aux; for j in $B/jar/core.jar $B/jar/jso-impl.jar $B/jar/interop.jar $B/jar/platform.jar /usr/share/java/jzlib.jar; do jar xf $j; done)
(cd aux; tar cf - org/teavm/classlib org/teavm/platform org/teavm/jso org/teavm/runtime org/teavm/interop org/teavm/backend/wasm/runtime $(ls org/teavm/backend/wasm/WasmRuntime*.class org/teavm/backend/wasm/WasmHeap*.class) com/jcraft/jzlib 2>/dev/null) | (cd rtlib; tar xf - --skip-old-files)
(cd rtlib; for j in ext-apis ext-spi ext-spi-util bridge; do jar xf $B/jar/$j.jar org/teavm/extension; done)
if [ ! -f cldr.zip ]; then (cd cldr; jar xf $B/jar/classlib.jar org/teavm/classlib/impl/unicode/cldr-json.zip; mkdir -p x; cd x; jar xf ../org/teavm/classlib/impl/unicode/cldr-json.zip; ls; jar cfM $B/cldr.zip root en supplemental); fi
cp cldr.zip rtlib/org/teavm/classlib/impl/unicode/cldr-json.zip
java -cp $CP org.teavm.compiler.bootstrap.tools.ArchiveBuilder rtlib dist/runtime.bin.gz
