set -e
export GOROOT=/work/go/goroot GOOS=wasip1 GOARCH=wasm GOFLAGS=-trimpath
rm -rf /work/go/pkg; mkdir -p /work/go/pkg
$GOROOT/bin/go list -deps -export -f '{{if .Export}}{{.ImportPath}} {{.Export}}{{end}}' \
  bufio encoding/hex os strconv sort strings math fmt slices maps cmp unicode math/bits math/rand math/rand/v2 math/cmplx container/heap container/list container/ring bytes unicode/utf8 unicode/utf16 errors iter time sync sync/atomic regexp io log hash/fnv hash/maphash math/big > list.txt
wc -l list.txt
while read p f; do mkdir -p pkg/$(dirname $p); cp $f pkg/$p.a; done < list.txt
du -sb pkg; tar cf pkg.tar pkg; brotli -q 9 -c pkg.tar | wc -c
