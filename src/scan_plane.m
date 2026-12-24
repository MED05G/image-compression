% SCAN PLANE
%
% Turns a binary plane into a vector in a chosen scan order. The order
% decides how long the runs are (compare the zig-zag scan of JPEG).
%
% Parameters:
%   P      M x N logical plane
%   scan   'row' (row by row), 'col' (column by column) or
%          'snake' (row by row, every second row reversed)
% Returns:
%   v      (M*N) x 1 logical vector
%
function v = scan_plane(P, scan)
    switch scan
        case 'row'
            v = reshape(P.', [], 1);
        case 'col'
            v = P(:);
        case 'snake'
            Q = P;
            Q(2:2:end, :) = Q(2:2:end, end:-1:1);
            v = reshape(Q.', [], 1);
        otherwise
            error('scan_plane: unknown scan order "%s"', scan);
    end
end
