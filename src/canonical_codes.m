% CANONICAL HUFFMAN CODES
%
% Assigns canonical code words from code lengths: sorted by length (then
% by symbol), each code is the previous one + 1, shifted left when the
% length grows. Only the lengths need to be stored in the file.
%
% Parameters:
%   L       vector of code lengths (symbol order)
% Returns:
%   codes   cell array, codes{i} = logical row vector of symbol i's code
%
function codes = canonical_codes(L)
    L = double(L(:));
    n = numel(L);
    codes = cell(n, 1);
    [~, order] = sortrows([L, (1:n)']);
    code = 0;
    prev = L(order(1));
    for i = 1:n
        j = order(i);
        code = code * 2^(L(j) - prev);
        codes{j} = dec2bin(code, L(j)) == '1';
        code = code + 1;
        prev = L(j);
    end
end
