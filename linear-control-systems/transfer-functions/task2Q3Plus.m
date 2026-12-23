clc;
clear;

syms G1 G2 G3 H1 H2 H3 x1 x2 x3 x4 C R
vars = [x1 x2 x3 x4 C R];
eqns = [x1 == R + x3 * -H1; x2 == x1 * G1 + x3 * -H2 ;x3 == x2 * G2; x4 == x2 + x3 + C * -H3; C == x4 * G3];
M = equationsToMatrix(eqns, vars)
N = rref(M)
Gs = -N(5,6)