function plot_gitmap_linked(varargin)
%PLOT_GITMAP_LINKED Linked primary 2D facets + secondary 3D + data table.
%
%   plot_gitmap_linked
%   plot_gitmap_linked('CsvPath', path)
%   plot_gitmap_linked('ShowLabels', true)
%
%   Design (from Drive visualization research):
%     - Primary: 2D field × quality faceted by language (accurate comparison)
%     - Secondary: 3D language × field × quality (spatial overview)
%     - Table: accessible alternate path; row selection highlights points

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
    [~, langIdx] = ismember(T.language, languages);
    colors = cmap(langIdx, :);

    xLang = double(categorical(T.language, languages));
    yField = double(categorical(T.field, fields));
    zQual = T.quality_score;
    sizes = 36 + 40 * log10(max(T.stars, 1));

    fig = figure( ...
        'Name', 'gitmap linked (2D primary + 3D overview)', ...
        'Color', 'w', ...
        'Units', 'normalized', ...
        'Position', [0.04 0.04 0.92 0.88]);

    % Top: primary 2D facets
    pTop = uipanel(fig, ...
        'Title', 'Primary — field × quality by language (accurate comparison)', ...
        'Units', 'normalized', 'Position', [0.02 0.40 0.96 0.58], ...
        'BackgroundColor', 'w');

    nLang = numel(languages);
    nCols = min(3, nLang);
    nRows = ceil(nLang / nCols);
    tTop = tiledlayout(pTop, nRows, nCols, 'TileSpacing', 'compact', 'Padding', 'compact');

    h2d = gobjects(nLang, 1);
    for i = 1:nLang
        lang = string(languages{i});
        ax = nexttile(tTop);
        mask = T.language == lang;
        Ti = T(mask, :);
        xi = double(categorical(Ti.field, fields)) + 0.08 * randn(height(Ti), 1);
        yi = Ti.quality_score;
        si = 36 + 36 * log10(max(Ti.stars, 1));

        h2d(i) = scatter(ax, xi, yi, si, cmap(i, :), 'filled', ...
            'MarkerFaceAlpha', 0.85, 'MarkerEdgeColor', [0.25 0.25 0.25], ...
            'DisplayName', char(lang));
        h2d(i).UserData = struct( ...
            'rowIndex', find(mask), ...
            'xField', double(categorical(Ti.field, fields)), ...
            'yQual', yi);

        grid(ax, 'on'); box(ax, 'on');
        xlim(ax, [0.5, numel(fields) + 0.5]);
        ylim(ax, [0, 100]);
        xticks(ax, 1:numel(fields));
        xticklabels(ax, fields);
        xtickangle(ax, 30);
        ylabel(ax, 'Quality');
        title(ax, languages{i});

        if p.Results.ShowLabels
            for r = 1:height(Ti)
                text(ax, xi(r), yi(r), "  " + Ti.repo(r), ...
                    'FontSize', 7, 'Interpreter', 'none');
            end
        end
    end

    % Bottom-left: secondary 3D
    p3 = uipanel(fig, ...
        'Title', 'Secondary — 3D overview', ...
        'Units', 'normalized', 'Position', [0.02 0.02 0.40 0.36], ...
        'BackgroundColor', 'w');
    ax3 = axes(p3);
    h3 = scatter3(ax3, xLang, yField, zQual, sizes, colors, 'filled', ...
        'MarkerFaceAlpha', 0.85, 'MarkerEdgeColor', [0.2 0.2 0.2]);
    h3.UserData = struct( ...
        'rowIndex', (1:height(T))', ...
        'xLang', xLang, ...
        'yField', yField, ...
        'zQual', zQual);
    grid(ax3, 'on'); box(ax3, 'on'); view(ax3, 42, 22);
    xlim(ax3, [0.5, numel(languages) + 0.5]);
    ylim(ax3, [0.5, numel(fields) + 0.5]);
    zlim(ax3, [0, 100]);
    xticks(ax3, 1:numel(languages)); xticklabels(ax3, languages); xtickangle(ax3, 25);
    yticks(ax3, 1:numel(fields)); yticklabels(ax3, fields); ytickangle(ax3, 25);
    xlabel(ax3, 'Language'); ylabel(ax3, 'Field'); zlabel(ax3, 'Quality');

    % Bottom-right: data table
    pTbl = uipanel(fig, ...
        'Title', 'Data table — select a row to highlight', ...
        'Units', 'normalized', 'Position', [0.44 0.02 0.54 0.36], ...
        'BackgroundColor', 'w');
    colNames = {'repo', 'language', 'field', 'quality_score', 'stars'};
    tblData = [cellstr(T.repo), cellstr(T.language), cellstr(T.field), ...
        num2cell(T.quality_score), num2cell(T.stars)];
    uit = uitable(pTbl, ...
        'Data', tblData, ...
        'ColumnName', colNames, ...
        'Units', 'normalized', ...
        'Position', [0.02 0.02 0.96 0.96], ...
        'RowName', [], ...
        'ColumnWidth', {220, 90, 100, 90, 80});

    state = struct();
    state.T = T;
    state.languages = languages;
    state.fields = fields;
    state.h2d = h2d;
    state.h3 = h3;
    state.baseSizes2d = arrayfun(@(h) h.SizeData, h2d, 'UniformOutput', false);
    state.baseSize3 = h3.SizeData;
    state.uit = uit;
    fig.UserData = state;

    uit.CellSelectionCallback = @(~, event) localSelectRows(fig, event);

    dcm = datacursormode(fig);
    dcm.Enable = 'on';
    dcm.UpdateFcn = @(~, event) localCursor(fig, event);
end

function txt = localCursor(fig, event)
    state = fig.UserData;
    T = state.T;
    target = event.Target;
    pos = event.Position;
    row = [];

    if isprop(target, 'UserData') && isstruct(target.UserData) && isfield(target.UserData, 'rowIndex')
        ud = target.UserData;
        rows = ud.rowIndex;
        if isfield(ud, 'zQual')
            d = (ud.xLang - pos(1)).^2 + (ud.yField - pos(2)).^2 + (ud.zQual - pos(3)).^2;
        else
            d = (ud.xField - pos(1)).^2 + (ud.yQual - pos(2)).^2;
        end
        [~, k] = min(d);
        row = rows(k);
    end

    if isempty(row)
        txt = {'No match'};
        return
    end

    localHighlight(fig, row);
    txt = {
        char("Repo: " + T.repo(row))
        char("Language: " + T.language(row))
        char("Field: " + T.field(row))
        sprintf('Quality: %.2f', T.quality_score(row))
        sprintf('Stars: %d', T.stars(row))
        };
end

function localSelectRows(fig, event)
    if isempty(event.Indices)
        return
    end
    localHighlight(fig, unique(event.Indices(:, 1)));
end

function localHighlight(fig, rows)
    state = fig.UserData;
    T = state.T;
    rows = rows(:);
    rows = rows(rows >= 1 & rows <= height(T));

    for i = 1:numel(state.h2d)
        state.h2d(i).SizeData = state.baseSizes2d{i};
        state.h2d(i).MarkerEdgeColor = [0.25 0.25 0.25];
        state.h2d(i).LineWidth = 0.5;
    end
    state.h3.SizeData = state.baseSize3;
    state.h3.MarkerEdgeColor = [0.2 0.2 0.2];
    state.h3.LineWidth = 0.5;

    if isempty(rows)
        return
    end

    languages = string(state.languages);
    for r = rows'
        panel = find(languages == T.language(r), 1);
        if isempty(panel)
            continue
        end
        localRows = state.h2d(panel).UserData.rowIndex;
        k = find(localRows == r, 1);
        if isempty(k)
            continue
        end
        sd = state.h2d(panel).SizeData;
        if isscalar(sd)
            sd = repmat(sd, numel(localRows), 1);
        end
        sd = sd(:);
        sd(k) = sd(k) * 2.2;
        state.h2d(panel).SizeData = sd;
        state.h2d(panel).MarkerEdgeColor = [0.85 0.15 0.10];
        state.h2d(panel).LineWidth = 1.2;
    end

    sd3 = state.h3.SizeData;
    if isscalar(sd3)
        sd3 = repmat(sd3, height(T), 1);
    end
    sd3 = sd3(:);
    sd3(rows) = sd3(rows) * 2.2;
    state.h3.SizeData = sd3;
    state.h3.MarkerEdgeColor = [0.85 0.15 0.10];
    state.h3.LineWidth = 1.2;
end
