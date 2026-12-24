% COMPRESSION RATIO
%
% Honest compression ratio: original bytes (1 byte per pixel) divided by
% the size of the complete compressed file, headers and CRCs included.
%
% Parameters:
%   X   original uint8 image
%   C   compressed struct
% Returns:
%   cr      compression ratio (> 1 means smaller)
%   nbytes  compressed size in bytes
%
function [cr, nbytes] = compression_ratio(X, C)
    nbytes = numel(serialize_compressed(C));
    cr = numel(X) / nbytes;
end
