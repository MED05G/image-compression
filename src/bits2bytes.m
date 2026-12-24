% BITS TO BYTES
%
% Packs a logical vector into bytes, most significant bit first. The last
% byte is padded with zeros.
%
% Parameters:
%   bits    logical vector
% Returns:
%   bytes   uint8 column vector, ceil(numel(bits)/8) long
%
function bytes = bits2bytes(bits)
    bits = logical(bits(:));
    pad = mod(-numel(bits), 8);
    B = reshape([bits; false(pad, 1)], 8, []);
    bytes = uint8([128 64 32 16 8 4 2 1] * double(B))';
end
