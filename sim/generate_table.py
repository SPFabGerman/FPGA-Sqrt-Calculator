from math import *

def psqrt(x, p=8): return int(sqrt(x)*2**p)

for i in range(512):
    x = i*2**7
    y = psqrt(x)
    y = hex(y)[2:]
    print(str(i) + ": " + y + ";")
