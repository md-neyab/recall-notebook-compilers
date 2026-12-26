cd /work/llvm; ninja -C out -k 50 $(cat libs.txt) > out2.log 2>&1; echo DONE >> out2.log
