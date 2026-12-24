% SERIALIZE COMPRESSED  (custom file format, PNG-style chunks)
%
% File layout:
%   magic   8 bytes: 89 49 4D 43 0D 0A 1A 0A   ("\x89IMC\r\n\x1a\n")
%   chunks  [length u32][type 4 chars][data][CRC-32 of type+data u32]
%     HEAD  version u8, method u8 (1 lossless, 2 svd), rows u32, cols u32,
%           lossless: gray u8, scan u8 (1 row, 2 col, 3 snake)
%           svd:      k u32, quantized u8, measure u8 (1 sum, 2 energy),
%                     q single
%     PLAN  x8      lossless: one chunk per bit-plane (LSB first)
%     SVAL          svd: singular values (single if quantized, else double)
%     UMAT, VMAT    svd: U and V, column-major (int8 or double)
%     SCAL          svd, quantized only: column scales su, sv (single)
%     IEND          empty, marks the end
%   All numbers little-endian.
%
% Parameters:
%   C       struct from lossless_compress or svd_compress
% Returns:
%   bytes   uint8 column vector (exactly what save_compressed writes)
%
function bytes = serialize_compressed(C)
    magic = uint8([137 73 77 67 13 10 26 10])';
    switch C.method
        case 'lossless'
            scanId = find(strcmp(C.scan, {'row', 'col', 'snake'}));
            head = [uint8(1); uint8(1); u32(C.rows); u32(C.cols); ...
                    uint8(C.gray); uint8(scanId)];
            body = chunk('HEAD', head);
            for b = 1:8
                body = [body; chunk('PLAN', C.planes{b})]; %#ok<AGROW>
            end
        case 'svd'
            measureId = find(strcmp(C.measure, {'sum', 'energy'}));
            head = [uint8(1); uint8(2); u32(C.rows); u32(C.cols); u32(C.k); ...
                    uint8(C.quantized); uint8(measureId); ...
                    typecast(single(C.q), 'uint8')'];
            body = chunk('HEAD', head);
            if C.quantized
                body = [body; chunk('SVAL', typecast(single(C.s(:)), 'uint8'))];
                body = [body; chunk('UMAT', typecast(C.U(:), 'uint8'))];
                body = [body; chunk('VMAT', typecast(C.V(:), 'uint8'))];
                body = [body; chunk('SCAL', typecast(single([C.su(:); C.sv(:)]), 'uint8'))];
            else
                body = [body; chunk('SVAL', typecast(double(C.s(:)), 'uint8'))];
                body = [body; chunk('UMAT', typecast(double(C.U(:)), 'uint8'))];
                body = [body; chunk('VMAT', typecast(double(C.V(:)), 'uint8'))];
            end
        otherwise
            error('serialize_compressed: unknown method "%s"', C.method);
    end
    bytes = [magic; body; chunk('IEND', zeros(0, 1, 'uint8'))];
end

function bytes = chunk(type, data)
    data = reshape(uint8(data), [], 1);
    td = [uint8(type(:)); data];
    bytes = [u32(numel(data)); td; u32(crc32_bytes(td))];
end
