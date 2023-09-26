from math import sqrt

nachkommastellen = 8
tablesize = 2**9
stepsize = 2**16 // tablesize

def tobin(n, p=nachkommastellen): return int(n*2**p)
def tofixedpoint(n, p=nachkommastellen): return int(n*2**p) / 2**p

def gettablebounds(x):
    lowerbound = (x//stepsize)*stepsize
    upperbound = lowerbound+stepsize
    return (lowerbound, upperbound)

# Equals the result of the Table lookup on the chip
def gettableroots(x):
    lb, ub = gettablebounds(x)
    # We need to use tofixedpoint here, otherwise the result may be rounded (upwards?) in later calculation
    return (tofixedpoint(sqrt(lb)), tofixedpoint(sqrt(ub)))

# use tobin(tableroot(x)) to get result for VHDL implementation
def tableroot(x):
    lb, ub = gettablebounds(x)
    lr, ur = gettableroots(x) # This should be the result of the M9K Memory Block
    relpos = (x-lb) / stepsize
    return tofixedpoint(lr + (ur-lr)*relpos)
