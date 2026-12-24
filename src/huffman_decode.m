% HUFFMAN DECODE
%
% Inverse of huffman_encode. Rebuilds the canonical code from the stored
% lengths and decodes the bitstream bit by bit.
%
% Parameters:
%   bytes     uint8 vector starting with a huffman_encode block
% Returns:
%   symbols   decoded column vector
%   used      number of bytes consumed
%
function [symbols, used] = huffman_decode(bytes)
    bytes = uint8(bytes(:));
    p = 1;
    nsym = rd_u32(bytes, p); p = p + 4;
    nout = rd_u32(bytes, p); p = p + 4;
    [syms, k] = varint_decode(bytes(p:end), nsym); p = p + k;
    L = double(bytes(p:p + nsym - 1)); p = p + nsym;
    nbits = rd_u32(bytes, p); p = p + 4;
    nbytes = ceil(nbits / 8);
    bits = bytes2bits(bytes(p:p + nbytes - 1), nbits);
    used = p + nbytes - 1;

    % canonical decoding tables
    [~, order] = sortrows([L, (1:nsym)']);
    sL = L(order);
    sS = syms(order);
    maxL = max(L);
    count = accumarray(sL, 1, [maxL, 1]);
    firstCode = zeros(maxL, 1);
    firstIdx = zeros(maxL, 1);
    code = 0; idx = 1;
    for l = 1:maxL
        firstCode(l) = code;
        firstIdx(l) = idx;
        idx = idx + count(l);
        code = (code + count(l)) * 2;
    end

    % bit-by-bit decoding
    symbols = zeros(nout, 1);
    k = 0; code = 0; len = 0;
    for i = 1:nbits
        code = code * 2 + bits(i);
        len = len + 1;
        off = code - firstCode(len);
        if off < count(len)
            k = k + 1;
            symbols(k) = sS(firstIdx(len) + off);
            code = 0; len = 0;
        end
    end
    assert(k == nout, 'huffman_decode: corrupted stream');
end
