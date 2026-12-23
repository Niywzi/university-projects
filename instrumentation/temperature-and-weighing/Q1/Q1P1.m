clc; clear; close all;

% Dataset 1
% VariableNamingRule , preserve prevents MATLAB from changing the names
d1 = readtable("dataset1.xlsx", "VariableNamingRule", "preserve");
T1 = d1{:,1};      % Temperature
Y1 = d1{:,2};      % Resistance

% Dataset 2
d2 = readtable("dataset2.xlsx", "VariableNamingRule", "preserve");
T2 = d2{:,1};      % Temperature
Y2 = d2{:,2};      % Resistance

% Dataset 3
d3 = readtable("dataset3.xlsx", "VariableNamingRule", "preserve");
T3 = d3{:,1};      % Temperature
Y3 = d3{:,2};      % Voltage