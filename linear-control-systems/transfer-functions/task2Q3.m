clc;
clear;

syms G1 G2 G3 H1 H2 H3 G1i G2i G3i G1o G2o C H1o H2o H3o R
vars = [G1i G2i G3i G1o G2o C H1o H2o H3o R ];
eqns = [G1i == R - H1o; G1o == G1i * G1; G2i == G1o - H2o; G2o == G2i * G2;
    G3i == G2i + G2o - H3o; H1o == G2o * H1; H2o == G2o * H2; C == G3i * G3; H3o == C * H3;];
M = equationsToMatrix(eqns, vars)
N = rref(M)
Gs = -N(6,10)