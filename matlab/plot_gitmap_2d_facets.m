function fig = plot_gitmap_2d_facets(varargin)
%PLOT_GITMAP_2D_FACETS Primary 2D view: field × quality, faceted by language.
%
%   plot_gitmap_2d_facets
%   plot_gitmap_2d_facets('CsvPath', path)
%   plot_gitmap_2d_facets('ShowLabels', true)
%
%   X = field (categorical), Y = quality_score. One panel per language.
%   Preferred over 3D for accurate quantitative comparison.

    p = inputParser;
    addParameter(p, 'CsvPath', '', @(s) ischar(s) || isstring(s));
    addParameter(p, 'ShowLabels', false, @islogical);
    parse(p, varargin{:});

    csvPath = char(p.Results.CsvPath);
    if isempty(csvPath)
        T = load_gitmap_data();
    else
        T = load_gitmap_data(csvPath);
    end

    languages = categories(categorical(T.language));
    fields = categories(categorical(T.field));
    cmap = gitmap_okabe_ito(numel(languages));

    nLang = numel(languages);
    nCols = min(3, nLang);
    nRows = ceil(nLang / nCols);

    fig = figure('Name', 'gitmap 2D facets (primary)', 'Color', 'w');
    tl = tiledlayout(fig, nRows, nCols, 'TileSpacing', 'compact', 'Padding', 'compact');

    for i = 1:nLang
        lang = string(languages{i});
        ax = nexttile(tl);
        Ti = T(T.language == lang, :);
        x = double(categorical(Ti.field, fields)) + 0.08 * randn(height(Ti), 1);
        y = Ti.quality_score;
        sizes = 36 + 36 * log10(max(Ti.stars, 1));

        h = scatter(ax, x, y, sizes, cmap(i, :), 'filled', ...
            'MarkerFaceAlpha', 0.85, 'MarkerEdgeColor', [0.25 0.25 0.25]);
        h.UserData = Ti;

        grid(ax, 'on'); box(ax, 'on');
        xlim(ax, [0.5, numel(fields) + 0.5]);
        ylim(ax, [0, 100]);
        xticks(ax, 1:numel(fields));
        xticklabels(ax, fields);
        xtickangle(ax, 35);
        ylabel(ax, 'Quality');
        title(ax, languages{i});

        if p.Results.ShowLabels
            for r = 1:height(Ti)
                text(ax, x(r), y(r), "  " + Ti.repo(r), ...
                    'FontSize', 7, 'Interpreter', 'none');
            end
        end
    end

    title(tl, 'Primary view — field × quality by language');
    xlabel(tl, 'Field');

    dcm = datacursormode(fig);
    dcm.Enable = 'on';
    dcm.UpdateFcn = @localFacetTip;
end

function txt = localFacetTip(~, event)
    Ti = event.Target.UserData;
    if isempty(Ti) || ~istable(Ti)
        txt = {'No data'};
        return
    end
    pos = event.Position;
    fields = categories(categorical(Ti.field));
    x0 = double(categorical(Ti.field, fields));
    d = (x0 - pos(1)).^2 + (Ti.quality_score - pos(2)).^2;
    [~, i] = min(d);
    txt = {
        char("Repo: " + Ti.repo(i))
        char("Language: " + Ti.language(i))
        char("Field: " + Ti.field(i))
        sprintf('Quality: %.2f', Ti.quality_score(i))
        sprintf('Stars: %d', Ti.stars(i))
        };
end
