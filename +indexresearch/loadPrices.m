function prices = loadPrices(path, dateFormat)
%LOADPRICES Read daily OHLC with optional volume from a normalized CSV.
arguments
    path (1,1) string
    dateFormat (1,1) string = "yyyy-MM-dd"
end

required = ["Date", "Open", "High", "Low", "Close"];
options = detectImportOptions(path, 'VariableNamingRule', 'preserve');
names = string(options.VariableNames);
missing = required(~ismember(required, names));
if ~isempty(missing)
    error('indexresearch:MissingColumns', '%s is missing columns: %s.', ...
        path, strjoin(missing, ', '));
end

numericColumns = required(2:end);
if ismember("Volume", names)
    numericColumns(end + 1) = "Volume";
end
options.SelectedVariableNames = ["Date", numericColumns];
options = setvartype(options, 'Date', 'datetime');
options = setvaropts(options, 'Date', 'InputFormat', dateFormat, 'DatetimeLocale', 'en_US');
options = setvartype(options, numericColumns, 'double');
options.ImportErrorRule = 'fill';
prices = readtable(path, options);

prices = prices(:, ["Date", numericColumns]);
end
