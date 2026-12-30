function smoke_test
%SMOKE_TEST Exercise the public runner with two synthetic index files.
folder = tempname;
mkdir(folder);
cleanup = onCleanup(@() rmdir(folder, 's')); %#ok<NASGU>

firstPath = fullfile(folder, 'WITH_VOLUME.csv');
writelines([
    "Date,Open,High,Low,Close,Volume"
    "2025-01-03,10,12,9,11,0"
    "2025-01-02,10,8,7,11,120"
    "2025-01-02,10,12,9,11,120"
    "2025-01-02,10,12,9,11,140"
    "2025-01-04,10,12,9,11,-1"
], firstPath);
writelines([
    "Date,Open,High,Low,Close"
    "2025-01-02,10,12,9,11"
    "2025-01-03,10,12,9,11"
], fullfile(folder, 'NO_VOLUME.csv'));

[prices, audit] = run_experiment(folder);
assert(height(audit) == 2);
withVolume = audit.Symbol == "WITH_VOLUME";
assert(audit.RowsRejected(withVolume) == 3);
assert(audit.InvalidOHLC(withVolume) == 1);
assert(audit.InvalidVolume(withVolume) == 1);
assert(audit.DuplicateDates(withVolume) == 1);
assert(isequal(prices{withVolume}.Volume, [120; 0]));
assert(issorted(prices{withVolume}.Date));
assert(~ismember('Volume', prices{~withVolume}.Properties.VariableNames));

raw = indexresearch.loadPrices(firstPath);
[~, ~, rejected] = indexresearch.checkData(raw);
assert(isequal(rejected.SourceRow, [2; 4; 5]));
fprintf('Index research smoke test passed.\n');
end
