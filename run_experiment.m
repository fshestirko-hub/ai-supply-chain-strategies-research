function [pricesBySymbol, audit] = run_experiment(dataFolder, dateFormat)
%RUN_EXPERIMENT Load and validate one daily price CSV per index.
arguments
    dataFolder (1,1) string = fullfile(fileparts(mfilename('fullpath')), "data", "raw")
    dateFormat (1,1) string = "yyyy-MM-dd"
end

if ~isfolder(dataFolder)
    error('indexresearch:MissingFolder', 'Data folder does not exist: %s', dataFolder);
end

files = dir(fullfile(dataFolder, '*.csv'));
if isempty(files)
    error('indexresearch:NoPriceFiles', 'Add one price CSV per index to %s.', dataFolder);
end

symbols = strings(numel(files), 1);
pricesBySymbol = cell(numel(files), 1);
audits = cell(numel(files), 1);
for i = 1:numel(files)
    [~, symbols(i)] = fileparts(files(i).name);
    path = fullfile(files(i).folder, files(i).name);
    raw = indexresearch.loadPrices(path, dateFormat);
    [pricesBySymbol{i}, auditRow] = indexresearch.checkData(raw);
    audits{i} = addvars(auditRow, symbols(i), 'Before', 1, 'NewVariableNames', 'Symbol');

    if height(pricesBySymbol{i}) < 2
        warning('indexresearch:TooFewBars', '%s has fewer than two usable bars.', files(i).name);
    end
end

audit = vertcat(audits{:});
end
