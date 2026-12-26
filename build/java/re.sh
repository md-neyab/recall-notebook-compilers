. /work/java/build/env.sh; cd $B; CP=$(cat cp.txt); APP=$B/jc/compiler:$B/jc/worker:$B/jar/javac.jar:$CP
cp -r overlay/. jc/src/
javac -nowarn -proc:none --limit-modules java.base -cp jt/cls:jc/worker:jc/compiler:$CP -d jc/compiler $(find overlay -name "*.java") 2>&1 | grep -A3 error
python3 -I /work/java/v.py jc
timeout 118 /usr/lib/jvm/java-21-openjdk-amd64/bin/java $D -Xmx5g -Xss64m -Dapp=$APP -cp drv:$APP Build ${O:-dist} ${1:-ADVANCED} 2>&1 | grep -A6 "ERROR\|Exc\|built" | head -50
