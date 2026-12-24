% BYTES TO BITS
%
% Inverse of bits2bytes.
%
% Parameters:
%   bytes   uint8 vector
%   n       number of bits to return
% Returns:
%   bits    n x 1 logical vector
%
function bits = bytes2bits(bytes, n)
    b = double(bytes(:)');
    B = false(8, numel(b));
    for j = 1:8
        B(j, :) = bitand(b, 2^(8 - j)) > 0;
    end
    bits = B(:);
    bits = bits(1:n);
end
