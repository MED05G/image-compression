% BINARY ENTROPY
%
% Entropy of a binary plane in bits per pixel: the lower bound for any
% coder that treats pixels as independent.
%
% Parameters:
%   bits   logical array
% Returns:
%   H      -p log2 p - (1-p) log2 (1-p), where p = share of ones
%
function H = binary_entropy(bits)
    p = mean(bits(:));
    if p == 0 || p == 1
        H = 0;
    else
        H = -p * log2(p) - (1 - p) * log2(1 - p);
    end
end
