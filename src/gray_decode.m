% GRAY DECODE
%
% Inverse of gray_encode: X = G XOR (G >> 1) XOR (G >> 2) XOR ...
%
% Parameters:
%   G   uint8 Gray-coded image
% Returns:
%   X   uint8 image with ordinary binary intensities
%
function X = gray_decode(G)
    assert(isa(G, 'uint8'), 'gray_decode: input must be uint8');
    X = G;
    s = bitshift(G, -1);
    while any(s(:))
        X = bitxor(X, s);
        s = bitshift(s, -1);
    end
end
