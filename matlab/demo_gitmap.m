%% gitmap MATLAB demo
% Run from anywhere; resolves CSV relative to this file.

clear; clc; close all;

here = fileparts(mfilename('fullpath'));
addpath(here);

% All languages
plot_gitmap_3d;

% One language
plot_gitmap_3d('Language', 'Python', 'ShowLabels', true);
