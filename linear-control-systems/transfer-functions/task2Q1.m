clc;
clear;

s=tf('s');
G1 = (1) / (s^2 + 2*s + 2);
G2 = (1) / (s^2 + 3*s + 3);
G3 = 1 / (s^2 + 6*s + 7);
H1 = 1 / (s + 2);
H2 = 1 / (s + 3);
H3 = 1 / (s + 5);

blueBox=feedback(G2,H2);
greenSub=series(G1,blueBox);
greenBox=feedback(greenSub,H1);
pinkBox=parallel(1,1/G2);
purpleBox=feedback(G3,H3);
whole1=series(greenBox,pinkBox);
Gs=series(whole1,purpleBox)

