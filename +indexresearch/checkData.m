function [clean, audit, rejected] = checkData(prices)
%CHECKDATA Validate normalized daily prices and return source-row diagnostics.
% Adapted from Homework 5B checkData. Keep the first valid row per date.

values = prices{:, ["Open", "High", "Low", "Close"]};
invalidDate = isnat(prices.Date);
invalidPrice = any(~isfinite(values) | values <= 0, 2);
invalidOHLC = any(values(:, 2) < values(:, [1 3 4]), 2) ...
    | any(values(:, 3) > values(:, [1 4]), 2);

hasVolume = ismember('Volume', prices.Properties.VariableNames);
invalidVolume = false(height(prices), 1);
if hasVolume
    invalidVolume = ~isfinite(prices.Volume) | prices.Volume < 0;
end

valid = find(~(invalidDate | invalidPrice | invalidOHLC | invalidVolume));
[~, firstAtDate] = unique(prices.Date(valid), 'stable');
duplicateDate = false(height(prices), 1);
duplicateDate(valid) = true;
duplicateDate(valid(firstAtDate)) = false;

accepted = valid(firstAtDate);
[clean, order] = sortrows(prices(accepted, :), 'Date');
rejectionFlags = table((1:height(prices))', invalidDate, invalidPrice, invalidOHLC, ...
    invalidVolume, duplicateDate, 'VariableNames', ...
    {'SourceRow', 'InvalidDate', 'InvalidPrice', 'InvalidOHLC', 'InvalidVolume', 'DuplicateDate'});
rejected = rejectionFlags(any(rejectionFlags{:, 2:end}, 2), :);

audit = table(height(prices), height(clean), height(rejected), sum(invalidDate), ...
    sum(invalidPrice), sum(invalidOHLC), sum(invalidVolume), sum(duplicateDate), ...
    sum(order(:) ~= (1:numel(order))'), hasVolume, 'VariableNames', ...
    {'RowsIn', 'RowsOut', 'RowsRejected', 'InvalidDates', 'InvalidPrices', ...
    'InvalidOHLC', 'InvalidVolume', 'DuplicateDates', 'RowsReordered', 'HasVolume'});
end
