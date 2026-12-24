% ENCODE PLANE
%
% Compresses one scanned bit-plane with the best of three coders and
% stores a 1-byte flag in front, so a noisy plane is never made larger
% than raw + 1 byte.
%   flag 0: raw bits         [0][packed bits]
%   flag 1: RLE              [1][first bit][nruns u32][runs varint]
%   flag 2: RLE + Huffman    [2][first bit][huffman_encode(runs)]
%
% Parameters:
%   bits     logical vector (one scanned plane)
% Returns:
%   bytes    uint8 column vector
%   method   'raw', 'RLE' or 'RLE+Huff'
%   nruns    number of runs in the plane
%
function [bytes, method, nruns] = encode_plane(bits)
    bits = logical(bits(:));
    [runs, first] = rle_encode(bits);
    nruns = numel(runs);
    cand = cell(3, 1);
    cand{1} = [uint8(0); bits2bytes(bits)];
    cand{2} = [uint8(1); uint8(first); u32(nruns); varint_encode(runs)];
    cand{3} = [uint8(2); uint8(first); huffman_encode(runs)];
    [~, i] = min(cellfun(@numel, cand));
    bytes = cand{i};
    names = {'raw', 'RLE', 'RLE+Huff'};
    method = names{i};
end
