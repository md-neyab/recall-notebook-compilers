. /work/java/build/env.sh; cd $B
CP=$LIBS:$B/m/stub
mod() { # name dir release [extra]
  local n=$1 d=$2 r=$3; shift 3
  mkdir -p m/$n; [ -f jar/$n.jar ] && { CP=$CP:$B/jar/$n.jar; return; }
  find $T/$d/src/main/java -name "*.java" > $n.src
  if ! javac -nowarn --release $r -encoding UTF-8 -d m/$n -cp $CP "$@" @$n.src > $n.log 2>&1; then echo "FAIL $n"; grep -A3 "error:" $n.log | head -30; exit 1; fi
  [ -d $T/$d/src/main/resources ] && cp -r $T/$d/src/main/resources/. m/$n/
  mkdir -p jar; jar cf jar/$n.jar -C m/$n .; CP=$CP:$B/jar/$n.jar; echo "ok $n"
}
R=17
mod ext-apis extension/apis 11 -proc:none
mod ext-spi-util extension/spi-util 11 -proc:none
mod ext-spi extension/spi 11 -proc:none
mod ext-proc extension/processor $R -proc:none
mod interop interop/core 11 -proc:none
mod meta-api metaprogramming/api 11 -proc:none
mod core core $R -proc:none
mod jso-core jso/core 11 -proc:none
mod jso-apis jso/apis 11 -proc:none
mod platform platform $R -proc:none
mod jso-impl jso/impl $R -proc:none
mod meta-impl metaprogramming/impl $R -proc:none
mod classlib classlib $R -processorpath jar/ext-proc.jar:jar/ext-apis.jar:jar/ext-spi.jar
T=$B/tcopy; mod tooling tools/core $R -proc:none; T=/work/src/konsoletyper/teavm
mod bridge extension/bridge 11 -proc:none
echo $CP > cp.txt
# class library data
if [ ! -f jar/.tz ]; then
 mkdir -p clgen/org/teavm/classlib/impl/tz clgen/org/teavm/classlib/impl/currency
 java -cp $CP org.teavm.classlib.impl.tz.TimeZoneCache $B/clgen/org/teavm/classlib/impl/tz/cache | tail -1
 java -cp $CP org.teavm.classlib.impl.currency.CurrenciesGenerator $T/classlib/src/main/data/iso4217.xml $B/clgen/org/teavm/classlib/impl/currency/iso4217.bin
 jar uf jar/classlib.jar -C clgen .
 # runtime of the made programs
 W=$T/core/src/main/js/wasm-gc-runtime; mkdir -p rt/org/teavm/backend/wasm
 for x in simple:wasm-gc-runtime:iife module:wasm-gc-module-runtime:esm; do IFS=: read a b c <<< $x
  /work/esb/node_modules/.bin/esbuild $W/$a-wrapper.ts --bundle --platform=neutral --format=$c --target=es2022 '--external:node:*' --outfile=rt/org/teavm/backend/wasm/$b.js
  m=; [ $c = esm ] && m=--module
  /work/esb/node_modules/.bin/uglifyjs rt/org/teavm/backend/wasm/$b.js -m --toplevel $m --mangle "reserved=['TeaVM']" -o rt/org/teavm/backend/wasm/$b.min.js
 done
 jar uf jar/core.jar -C rt .
 touch jar/.tz
fi
mod boot bootstrap-compiler/core $R -proc:none
mkdir -p tcopy/boot; F=tcopy/boot/BootstrapCompilerPatches.java # Rhino keeps its own name here
sed 's/org\.teavm\.rhino\.javascript/org.mozilla.javascript/' $T/bootstrap-compiler/core/src/main/java/org/teavm/compiler/bootstrap/BootstrapCompilerPatches.java > $F
javac -nowarn --release 17 -proc:none -cp $CP -d m/boot $F && jar cf jar/boot.jar -C m/boot .
echo $CP > cp.txt
