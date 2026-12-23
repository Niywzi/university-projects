clc;
clear;

s=tf('s');
G1 = (1) / (s^2 + 2*s + 2);
G2 = (1) / (s^2 + 3*s + 3);
G3 = 1 / (s^2 + 6*s + 7);
H1 = 1 / (s + 2);
H2 = 1 / (s + 3);
H3 = 1 / (s + 5);

G1.InputName = "G1i";
G2.InputName = "G2i";
G3.InputName = "G3i";

G1.OutputName = "G1o";
G2.OutputName = "G2o";
G3.OutputName = "C";

H1.InputName = "G2o";
H2.InputName = "G2o";
H3.InputName = "C";

H1.OutputName = "H1o";
H2.OutputName = "H2o";
H3.OutputName = "H3o";

sb1 = sumblk("G1i = R - H1o");
sb2 = sumblk("G2i = G1o - H2o");
sb3 = sumblk("G3i = G2o + G2i - H3o");

sys = connect(G1, G2, G3, H1, H2, H3, sb1, sb2, sb3, "R", "C");
sys = tf(sys)