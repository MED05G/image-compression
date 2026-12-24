% LOAD COMPRESSED
%
% Reads a file written by save_compressed and checks its integrity.
%
% Parameters:
%   filename   input file
% Returns:
%   C          struct usable by lossless_restore or svd_restore
%
function C = load_compressed(filename)
    fid = fopen(filename, 'r');
    if fid < 0
        error('load_compressed: cannot open %s', filename);
    end
    bytes = fread(fid, Inf, '*uint8');
    fclose(fid);
    C = deserialize_compressed(bytes);
end
