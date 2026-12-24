% TO GRAY UINT8
%
% Makes sure the input is an 8-bit grayscale image. RGB images are
% converted with rgb2gray (Y = 0.299 R + 0.587 G + 0.114 B).
%
% Parameters:
%   X   image (gray or RGB, any numeric class)
% Returns:
%   X   uint8 grayscale image
%
function X = to_gray_uint8(X)
    if size(X, 3) == 3
        X = rgb2gray(X);
    end
    if ~isa(X, 'uint8')
        X = im2uint8(X);
    end
end
