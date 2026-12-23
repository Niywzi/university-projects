clc;
clear;
close all;

G15 = tf([5], [1 2 5]);
G16 = tf([125], [1 27 55 125]);
G17 = tf([2045], [1 42 494 1018 2045]);

figure;
step(G15, G16, G17);