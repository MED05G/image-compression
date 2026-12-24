% SVD RESTORE
%
% Rebuilds the rank-k image X_k = U_k * diag(s_k) * V_k', then rounds and
% clips to 0..255 (the product is real-valued and can leave that range).
%
% Parameters:
%   C   struct from svd_compress or load_compressed
% Returns:
%   X   uint8 image, C.rows x C.cols (an approximation of the original)
%
function X = svd_restore(C)
    if C.quantized
        U = double(C.U) .* double(C.su);
        V = double(C.V) .* double(C.sv);
    else
        U = double(C.U);
        V = double(C.V);
    end
    Y = (U .* double(C.s(:)')) * V';
    X = uint8(min(max(round(Y), 0), 255));
end
