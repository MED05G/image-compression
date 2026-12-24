% RUN-LENGTH ENCODE (binary)
%
% A binary sequence alternates between 0-runs and 1-runs, so it is enough
% to store the first bit and the length of every run.
% Example: 0 0 1 1 1 0  ->  first = 0, runs = [2; 3; 1]
%
% Parameters:
%   bits    logical vector
% Returns:
%   runs    column vector of run lengths (sum(runs) = numel(bits))
%   first   value of the first bit (logical)
%
function [runs, first] = rle_encode(bits)
    bits = logical(bits(:));
    n = numel(bits);
    if n == 0
        runs = zeros(0, 1);
        first = false;
        return
    end
    first = bits(1);
    change = find(bits(2:end) ~= bits(1:end-1));   % last index of each run
    runs = diff([0; change; n]);
end
