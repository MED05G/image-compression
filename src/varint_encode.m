% VARINT ENCODE
%
% Variable-length byte code for non-negative integers: 7 data bits per
% byte, the top bit says "another byte follows". Small run lengths take
% 1 byte, long ones never overflow (no fixed uint8/uint16 limit).
%
% Parameters:
%   r       vector of non-negative integers
% Returns:
%   bytes   uint8 column vector
%
function bytes = varint_encode(r)
    r = double(r(:)');
    if isempty(r)
        bytes = zeros(0, 1, 'uint8');
        return
    end
    assert(all(r >= 0 & r == floor(r)), 'varint_encode: non-negative integers only');
    nb = max(1, ceil(log2(r + 1) / 7));            % bytes per value
    J = (0:max(nb) - 1)';                          % byte position
    B = mod(floor(r ./ 2.^(7 * J)), 128) + 128 * (J < nb - 1);
    bytes = uint8(B(J < nb));                      % column-major = value order
    bytes = bytes(:);                              % column even if B is one row
end
