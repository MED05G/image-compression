% VARINT DECODE
%
% Reads `count` integers written by varint_encode from the start of a
% byte vector.
%
% Parameters:
%   bytes   uint8 vector (may hold more data after the integers)
%   count   number of integers to read
% Returns:
%   r       count x 1 vector of integers
%   used    number of bytes consumed
%
function [r, used] = varint_decode(bytes, count)
    if count == 0
        r = zeros(0, 1);
        used = 0;
        return
    end
    b = double(bytes(:));
    ends = find(b < 128, count);                   % last byte of each value
    assert(numel(ends) == count, 'varint_decode: truncated data');
    used = ends(end);
    b = b(1:used);
    id = cumsum([1; b(1:end-1) < 128]);            % value index of each byte
    starts = [1; ends(1:end-1) + 1];
    pos = (1:used)' - starts(id);                  % byte position in value
    r = accumarray(id, mod(b, 128) .* 2.^(7 * pos));
end
