function cmap = gitmap_okabe_ito(n)
%GITMAP_OKABE_ITO Okabe-Ito categorical palette (color-vision friendly).
%   cmap = gitmap_okabe_ito(n) returns an n-by-3 RGB matrix.

    base = [
        0.000 0.447 0.698   % blue
        0.902 0.624 0.000   % orange
        0.000 0.620 0.451   % bluish green
        0.800 0.475 0.655   % reddish purple
        0.337 0.706 0.914   % sky blue
        0.835 0.369 0.000   % vermillion
        0.941 0.894 0.259   % yellow
        0.000 0.000 0.000   % black
        ];

    if nargin < 1 || isempty(n)
        n = size(base, 1);
    end
    n = max(1, round(double(n)));
    idx = mod((0:n-1), size(base, 1)) + 1;
    cmap = base(idx, :);
end
