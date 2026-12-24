% DECODE PLANE
%
% Inverse of encode_plane.
%
% Parameters:
%   bytes   uint8 vector produced by encode_plane
%   n       number of bits in the plane (rows * cols)
% Returns:
%   bits    n x 1 logical vector (still in scan order)
%
function bits = decode_plane(bytes, n)
    bytes = uint8(bytes(:));
    switch bytes(1)
        case 0
            bits = bytes2bits(bytes(2:end), n);
        case 1
            first = bytes(2) == 1;
            nruns = rd_u32(bytes, 3);
            runs = varint_decode(bytes(7:end), nruns);
            bits = rle_decode(runs, first);
        case 2
            first = bytes(2) == 1;
            runs = huffman_decode(bytes(3:end));
            bits = rle_decode(runs, first);
        otherwise
            error('imc:format', 'decode_plane: unknown coder flag %d', bytes(1));
    end
    assert(numel(bits) == n, 'decode_plane: wrong number of bits');
end
