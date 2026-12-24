% GRAY ENCODE
%
% Binary-reflected Gray code of an 8-bit grayscale image. Neighbouring
% intensities (e.g. 127 and 128) differ in exactly one bit after coding,
% which gives longer runs in the bit-planes.
%
% Parameters:
%   X   uint8 image (any size)
% Returns:
%   G   uint8 Gray-coded image, G = X XOR (X >> 1)
%
function G = gray_encode(X)
    assert(isa(X, 'uint8'), 'gray_encode: input must be uint8');
    G = bitxor(X, bitshift(X, -1));
end
