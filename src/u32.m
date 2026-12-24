% U32
%
% Writes non-negative integers as 4-byte unsigned integers (little-endian,
% as typecast gives on PCs).
%
% Parameters:
%   x       scalar or vector of integers in [0, 2^32 - 1]
% Returns:
%   bytes   uint8 column vector, 4 bytes per value
%
function bytes = u32(x)
    bytes = typecast(uint32(x(:)), 'uint8');
    bytes = bytes(:);
end
