% FROM BITPLANES
%
% Merges 8 bit-planes back into an 8-bit image (inverse of to_bitplanes).
%
% Parameters:
%   P   M x N x 8 logical array, P(:,:,1) = LSB ... P(:,:,8) = MSB
% Returns:
%   G   uint8 image, M x N
%
function G = from_bitplanes(P)
    G = zeros(size(P, 1), size(P, 2), 'uint8');
    for b = 1:8
        G = G + uint8(P(:, :, b)) * uint8(2^(b - 1));
    end
end
