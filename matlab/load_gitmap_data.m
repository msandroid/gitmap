function T = load_gitmap_data(csvPath)
%LOAD_GITMAP_DATA Load gitmap repository snapshot CSV as a table.
%   T = load_gitmap_data()
%   T = load_gitmap_data(csvPath)
%
%   Expected columns include: repo, language, field, quality_score, stars.

    if nargin < 1 || isempty(csvPath)
        here = fileparts(mfilename('fullpath'));
        csvPath = fullfile(here, '..', 'data', 'github_repos_by_language.csv');
    end

    opts = detectImportOptions(csvPath, 'TextType', 'string');
    T = readtable(csvPath, opts);

    required = ["repo", "language", "field", "quality_score", "stars"];
    missing = required(~ismember(required, string(T.Properties.VariableNames)));
    if ~isempty(missing)
        error('gitmap:MissingColumns', 'Missing columns: %s', strjoin(missing, ', '));
    end

    T.quality_score = min(100, double(T.quality_score));
    T.stars = double(T.stars);
    T.language = string(T.language);
    T.field = string(T.field);
    T.repo = string(T.repo);
end
