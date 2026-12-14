%% gitmap MATLAB demo
% Primary: linked 2D facets + 3D overview + table
% Optional: standalone 3D / 2D helpers

clear; clc; close all;

here = fileparts(mfilename('fullpath'));
addpath(here);

% Recommended entry point
plot_gitmap_linked;

% Optional standalone views
% plot_gitmap_2d_facets;
% plot_gitmap_3d('Language', 'Python', 'ShowLabels', true);
