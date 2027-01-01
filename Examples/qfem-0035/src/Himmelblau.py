#!/usr/bin/python

# Himmelblau's function, a standard test for optimization
# It is 0 at its four minima, one of which is X = 3, Y = 2

from HimmelblauParams import *


def himmelblau(x, y):
    return (x**2 + y - 11.0) ** 2 + (x + y**2 - 7.0) ** 2


if __name__ == '__main__':
    with open('results.out', 'w') as f:
        f.write('{:.15g}'.format(himmelblau(X, Y)))
