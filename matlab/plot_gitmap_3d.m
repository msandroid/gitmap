function plot_gitmap_3d(varargin)
%PLOT_GITMAP_3D 3D map of GitHub repos by language, field, and quality.
%
%   plot_gitmap_3d
%   plot_gitmap_3d('Language', 'Python')
%   plot_gitmap_3d('CsvPath', 'path/to/github_repos_by_language.csv')
%   plot_gitmap_3d('ShowLabels', true)
%
%   Axes:
%     X = language (categorical)
%     Y = field (categorical)
%     Z = quality_score (0-100)
%   Marker size encodes log10(stars). Color encodes language.

    p = inputParser;
    addParameter(p, 'CsvPath', '', @(s) ischar(s) || isstring(s));
    addParameter(p, 'Language', 'all', @(s) ischar(s) || isstring(s));
    addParameter(p, 'ShowLabels', false, @islogical);
    parse(p, varargin{:});

    csvPath = char(p.Results.CsvPath);
    if isempty(csvPath)
        T = load_gitmap_data();
    else
        T = load_gitmap_data(csvPath);
    end

    langFilter = string(p.Results.Language);
    if langFilter ~= "all"
        T = T(T.language == langFilter, :);
        if isempty(T)
            error('gitmap:EmptyFilter', 'No rows for language "%s".', langFilter);
        end
    end

    languages = categories(categorical(T.language));
    fields = categories(categorical(T.field));

    x = double(categorical(T.language, languages));
    y = double(categorical(T.field, fields));
    z = T.quality_score;
    sizes = 36 + 40 * log10(max(T.stars, 1));

    % Okabe-Ito colors per language (color-vision friendly)
    cmap = gitmap_okabe_ito(numel(languages));
    [~, langIdx] = ismember(T.language, languages);
    colors = cmap(langIdx, :);

    figure('Name', 'gitmap 3D', 'Color', 'w');
    scatter3(x, y, z, sizes, colors, 'filled', ...
        'MarkerFaceAlpha', 0.85, 'MarkerEdgeColor', [0.2 0.2 0.2]);
    grid on;
    box on;
    view(42, 22);

    xlim([0.5, numel(languages) + 0.5]);
    ylim([0.5, numel(fields) + 0.5]);
    zlim([0, 100]);

    xticks(1:numel(languages));
    xticklabels(languages);
    xtickangle(30);

    yticks(1:numel(fields));
    yticklabels(fields);
    ytickangle(30);

    xlabel('Language');
    ylabel('Field');
    zlabel('Quality score');
    title('gitmap — repositories by language × field × quality');

    % Legend by language
    hold on;
    hLeg = gobjects(numel(languages), 1);
    for i = 1:numel(languages)
        hLeg(i) = scatter3(nan, nan, nan, 60, cmap(i, :), 'filled');
    end
    legend(hLeg, languages, 'Location', 'eastoutside');
    hold off;

    if p.Results.ShowLabels
        for i = 1:height(T)
            text(x(i), y(i), z(i), "  " + T.repo(i), ...
                'FontSize', 7, 'Interpreter', 'none');
        end
    end

    % Data cursor shows repo name
    dcm = datacursormode(gcf);
    dcm.Enable = 'on';
    dcm.UpdateFcn = @(~, event) localTip(event, T, x, y, z);
end

function txt = localTip(event, T, x, y, z)
    pos = event.Position;
    d = (x - pos(1)).^2 + (y - pos(2)).^2 + (z - pos(3)).^2;
    [~, i] = min(d);
    txt = {
        char("Repo: " + T.repo(i))
        char("Language: " + T.language(i))
        char("Field: " + T.field(i))
        sprintf('Quality: %.2f', T.quality_score(i))
        sprintf('Stars: %d', T.stars(i))
        };
end
