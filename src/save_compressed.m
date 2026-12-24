% SAVE COMPRESSED
%
% Writes a compressed image to disk in the custom format
% (see serialize_compressed). Suggested extensions: .gbp (lossless),
% .svdc (SVD).
%
% Parameters:
%   filename   output file
%   C          struct from lossless_compress or svd_compress
% Returns:
%   nbytes     file size in bytes
%
function nbytes = save_compressed(filename, C)
    bytes = serialize_compressed(C);
    fid = fopen(filename, 'w');
    if fid < 0
        error('save_compressed: cannot open %s', filename);
    end
    fwrite(fid, bytes, 'uint8');
    fclose(fid);
    nbytes = numel(bytes);
end
