set -e
. /work/java/build/env.sh; cd $B; S=/work/src/openjdk/jdk25u; CP=$(cat cp.txt)
mkdir -p jt/tools jt/gen jt/cls
javac -nowarn -d jt/tools $(find $S/make/langtools/tools -name "*.java" | grep -vE "anttasks|genstubs|crules") 2>&1 | grep error -A2 || true
R=com/sun/tools/javac/resources; mkdir -p jt/gen/$R
for f in compiler launcher; do java -cp jt/tools:$S/make/langtools/tools propertiesparser.PropertiesParser -compile $S/src/jdk.compiler/share/classes/$R/$f.properties $B/jt/gen/$R; done
cd $S/src/jdk.compiler/share/classes
for f in compiler launcher javac; do java -cp $B/jt/tools:$S/make/langtools/tools compileproperties.CompileProperties -compile ./$R/$f.properties $B/jt/gen/$R/$f.java java.util.ListResourceBundle; done
cd $B; ls jt/gen/$R
find $S/src/jdk.compiler/share/classes $S/src/java.compiler/share/classes $S/src/jdk.internal.opt/share/classes $S/src/java.base/share/classes/jdk/internal/jmod jt/gen -name "*.java" ! -name module-info.java > jt/src
javac -nowarn -proc:none -encoding UTF-8 --limit-modules java.base --add-exports java.base/jdk.internal.javac=ALL-UNNAMED --add-exports java.base/jdk.internal.misc=ALL-UNNAMED --add-exports java.base/jdk.internal.module=ALL-UNNAMED --add-exports java.base/sun.reflect.annotation=ALL-UNNAMED -d jt/cls @jt/src 2>&1 | grep -A3 "error" | head -20 || true
jar cf jar/javac.jar -C jt/cls .
JC=/work/src/konsoletyper/teavm-javac
mkdir -p jc/worker jc/compiler jc/emu
javac -nowarn -proc:none -cp $CP -d jc/worker $(find $JC/worker/src/main -name "*.java")
rm -rf jc/src; cp -r $JC/compiler/src/main/java jc/src
[ -d $B/overlay ] && cp -r $B/overlay/. jc/src/
javac -nowarn -proc:none --limit-modules java.base -cp jt/cls:jc/worker:$CP -d jc/compiler $(find jc/src -name "*.java")
javac -nowarn -proc:none -cp $CP -d jc/emu $(find $JC/compiler/src/classlibEmu -name "*.java")
[ -d $JC/compiler/src/main/resources ] && cp -r $JC/compiler/src/main/resources/. jc/compiler/; echo done
