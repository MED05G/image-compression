% HUFFMAN CODE LENGTHS
%
% Builds the Huffman tree from symbol counts by repeatedly merging the two
% lightest nodes, and returns the depth (code length) of every symbol.
%
% Parameters:
%   w   vector of positive symbol counts
% Returns:
%   L   column vector of code lengths, same order as w
%
function L = huffman_lengths(w)
    w = double(w(:));
    n = numel(w);
    L = zeros(n, 1);
    if n == 1
        L = 1;                                   % one symbol still needs 1 bit
        return
    end
    group = (1:n)';                              % node that holds each leaf
    gw = [w; inf(n - 1, 1)];                     % weight of every node
    for t = 1:n - 1
        [wa, a] = min(gw); gw(a) = inf;          % lightest node
        [wb, b] = min(gw); gw(b) = inf;          % second lightest
        new = n + t;
        gw(new) = wa + wb;                       % merged node
        m = group == a | group == b;             % leaves under the two nodes
        L(m) = L(m) + 1;                         % they move one level down
        group(m) = new;
    end
end
