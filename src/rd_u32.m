% READ U32
%
% Reads one 4-byte unsigned integer written by u32.
%
% Parameters:
%   bytes   uint8 vector
%   p       index of the first of the 4 bytes
% Returns:
%   x       the integer (double)
%
function x = rd_u32(bytes, p)
    if p + 3 > numel(bytes)
        error('imc:truncated', 'rd_u32: data ends before position %d', p + 3);
    end
    x = double(typecast(uint8(bytes(p:p + 3)), 'uint32'));
end
