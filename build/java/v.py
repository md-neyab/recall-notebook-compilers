import os,sys
n=0
for root in sys.argv[1:]:
    for d,_,fs in os.walk(root):
        for f in fs:
            if f.endswith('.class'):
                p=os.path.join(d,f); b=bytearray(open(p,'rb').read())
                if b[7]>65: b[7]=65; open(p,'wb').write(b); n+=1
print('patched',n)
