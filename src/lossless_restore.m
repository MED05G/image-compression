% LOSSLESS RESTORE
%
% Inverse of lossless_compress: decode every plane, unscan, merge the
% planes and undo the Gray code. The result is bit-for-bit the original.
%
% Parameters:
%   C   struct from lossless_compress or load_compressed
% Returns:
%   X   uint8 image, C.rows x C.cols
%
function X = lossless_restore(C)
    n = C.rows * C.cols;
    P = false(C.rows, C.cols, 8);
    for b = 1:8
        v = decode_plane(C.planes{b}, n);
        P(:, :, b) = unscan_plane(v, C.rows, C.cols, C.scan);
    end
    X = from_bitplanes(P);
    if C.gray
        X = gray_decode(X);
    end
end
