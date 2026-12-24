% RUN-LENGTH DECODE (binary)
%
% Inverse of rle_encode.
%
% Parameters:
%   runs    vector of run lengths
%   first   value of the first bit
% Returns:
%   bits    logical column vector
%
function bits = rle_decode(runs, first)
    runs = double(runs(:));
    vals = mod(double(first) + (0:numel(runs) - 1)', 2) == 1;   % alternate
    bits = repelem(vals, runs);
    bits = bits(:);
end
