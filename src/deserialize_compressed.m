% DESERIALIZE COMPRESSED
%
% Reads the custom file format written by serialize_compressed. Checks the
% magic number, the CRC-32 of every chunk and the format version; any
% damage raises an error.
%
% Parameters:
%   bytes   uint8 vector (file contents)
% Returns:
%   C       struct usable by lossless_restore or svd_restore
%
function C = deserialize_compressed(bytes)
    bytes = uint8(bytes(:));
    magic = uint8([137 73 77 67 13 10 26 10])';
    if numel(bytes) < 8 || ~isequal(bytes(1:8), magic)
        error('imc:magic', 'Not a compressed image file (bad magic number)');
    end

    % read and verify all chunks
    types = {}; datas = {};
    p = 9;
    while true
        len = rd_u32(bytes, p);
        if p + 11 + len > numel(bytes)
            error('imc:truncated', 'File ends inside a chunk');
        end
        td = bytes(p + 4:p + 7 + len);
        crc = rd_u32(bytes, p + 8 + len);
        type = char(td(1:4)');
        if double(crc32_bytes(td)) ~= crc
            error('imc:crc', 'CRC mismatch in chunk %s', type);
        end
        types{end + 1} = type; %#ok<AGROW>
        datas{end + 1} = td(5:end); %#ok<AGROW>
        p = p + 12 + len;
        if strcmp(type, 'IEND'), break; end
    end
    if ~strcmp(types{1}, 'HEAD')
        error('imc:format', 'First chunk must be HEAD');
    end

    % header
    h = datas{1};
    if h(1) ~= 1
        error('imc:version', 'Unsupported format version %d', h(1));
    end
    method = h(2);
    C.rows = rd_u32(h, 3);
    C.cols = rd_u32(h, 7);
    getChunk = @(t) datas{find(strcmp(types, t), 1)};
    switch method
        case 1
            C.method = 'lossless';
            C.gray = h(11) == 1;
            scans = {'row', 'col', 'snake'};
            C.scan = scans{h(12)};
            C.planes = datas(strcmp(types, 'PLAN'))';
            if numel(C.planes) ~= 8
                error('imc:format', 'Expected 8 PLAN chunks');
            end
        case 2
            C.method = 'svd';
            C.k = rd_u32(h, 11);
            C.quantized = h(15) == 1;
            measures = {'sum', 'energy'};
            C.measure = measures{h(16)};
            C.q = double(typecast(h(17:20), 'single'));
            k = C.k;
            if C.quantized
                C.s = typecast(getChunk('SVAL'), 'single');
                C.U = reshape(typecast(getChunk('UMAT'), 'int8'), C.rows, k);
                C.V = reshape(typecast(getChunk('VMAT'), 'int8'), C.cols, k);
                sc = typecast(getChunk('SCAL'), 'single');
                C.su = sc(1:k)';
                C.sv = sc(k + 1:2 * k)';
            else
                C.s = typecast(getChunk('SVAL'), 'double');
                C.U = reshape(typecast(getChunk('UMAT'), 'double'), C.rows, k);
                C.V = reshape(typecast(getChunk('VMAT'), 'double'), C.cols, k);
            end
        otherwise
            error('imc:format', 'Unknown method %d', method);
    end
end
