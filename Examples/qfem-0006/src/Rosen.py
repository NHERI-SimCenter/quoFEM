#!/usr/bin/python

# written: adamzs 06/20
# The global minimum is at (a, a^2)
#
# The function is a sum of two squares: f = f1^2 + f2^2. Least squares methods need
# the two parts, and not only their sum, so f1 and f2 are the outputs.

import sys

from RosenParams import *

def rosenbrock(x, y):
	a = 1.
	b = 100.
	return a - x, b**0.5*(y - x**2.)

if __name__ == "__main__":
	with open('results.out', 'w') as f:
		f1, f2 = rosenbrock(X, Y)
		f.write('{:.60g} {:.60g}'.format(f1, f2))

