% HUFFMAN ENCODE
%
% Own Huffman coder for a vector of non-negative integers (here: run
% lengths). Output layout:
%   [nsym u32][nout u32][symbols varint][lengths u8][nbits u32][bitstream]
%
% Parameters:
%   symbols   vector of non-negative integers
% Returns:
%   bytes     uint8 column vector (table + coded bits)
%
function bytes = huffman_encode(symbols)
    symbols = double(symbols(:));
    [syms, ~, loc] = unique(symbols);
    counts = accumarray(loc, 1);
    L = huffman_lengths(counts);
    assert(max(L) <= 52, 'huffman_encode: code too long');
    codes = canonical_codes(L);
    c = codes(loc);
    stream = [c{:}];
    bytes = [u32(numel(syms)); u32(numel(symbols)); varint_encode(syms); ...
             uint8(L); u32(numel(stream)); bits2bytes(stream)];
end
