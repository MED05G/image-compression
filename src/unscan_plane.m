% UNSCAN PLANE
%
% Inverse of scan_plane: puts a vector back into an M x N plane.
%
% Parameters:
%   v      (M*N) x 1 logical vector
%   rows   M
%   cols   N
%   scan   'row', 'col' or 'snake' (the order used by scan_plane)
% Returns:
%   P      M x N logical plane
%
function P = unscan_plane(v, rows, cols, scan)
    switch scan
        case 'row'
            P = reshape(v, cols, rows).';
        case 'col'
            P = reshape(v, rows, cols);
        case 'snake'
            P = reshape(v, cols, rows).';
            P(2:2:end, :) = P(2:2:end, end:-1:1);
        otherwise
            error('unscan_plane: unknown scan order "%s"', scan);
    end
end
