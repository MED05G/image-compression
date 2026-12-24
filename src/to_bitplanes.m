% TO BITPLANES
%
% Splits an 8-bit image into its 8 bit-planes (binary images).
%
% Parameters:
%   G   uint8 image, M x N
% Returns:
%   P   M x N x 8 logical array, P(:,:,1) = LSB ... P(:,:,8) = MSB
%
function P = to_bitplanes(G)
    assert(isa(G, 'uint8'), 'to_bitplanes: input must be uint8');
    P = false([size(G, 1), size(G, 2), 8]);
    for b = 1:8
        P(:, :, b) = bitget(G, b) == 1;
    end
end
