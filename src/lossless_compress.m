% LOSSLESS COMPRESS (bit-plane coding)
%
% 1. Gray code conversion (optional, default on)
% 2. split into 8 bit-planes
% 3. scan each plane into a vector
% 4. compress each plane with encode_plane (raw / RLE / RLE+Huffman)
%
% Parameters:
%   X         grayscale image (RGB is converted), M x N
%   useGray   true (default) = Gray code, false = plain binary planes
%   scan      'row' (default), 'col' or 'snake'
% Returns:
%   C         struct: method, rows, cols, gray, scan, planes{8},
%             stats (entropy, runs, bytes, coder per plane; not saved)
%
function C = lossless_compress(X, useGray, scan)
    if nargin < 2 || isempty(useGray), useGray = true; end
    if nargin < 3 || isempty(scan), scan = 'row'; end
    X = to_gray_uint8(X);
    G = X;
    if useGray
        G = gray_encode(X);
    end
    P = to_bitplanes(G);

    C.method = 'lossless';
    C.rows = size(X, 1);
    C.cols = size(X, 2);
    C.gray = logical(useGray);
    C.scan = scan;
    C.planes = cell(8, 1);
    C.stats.entropy = zeros(8, 1);
    C.stats.runs = zeros(8, 1);
    C.stats.bytes = zeros(8, 1);
    C.stats.coder = cell(8, 1);
    for b = 1:8
        v = scan_plane(P(:, :, b), scan);
        [C.planes{b}, coder, nruns] = encode_plane(v);
        C.stats.entropy(b) = binary_entropy(v);
        C.stats.runs(b) = nruns;
        C.stats.bytes(b) = numel(C.planes{b});
        C.stats.coder{b} = coder;
    end
end
