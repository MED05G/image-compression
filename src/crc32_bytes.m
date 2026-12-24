% CRC-32
%
% Standard CRC-32 checksum (polynomial 0xEDB88320, as in PNG and zip),
% used to detect corrupted chunks in the file format.
% Check value: crc32_bytes(uint8('123456789')) = 0xCBF43926.
%
% Parameters:
%   bytes   uint8 vector
% Returns:
%   c       uint32 checksum
%
function c = crc32_bytes(bytes)
    persistent T
    if isempty(T)
        T = zeros(256, 1, 'uint32');
        poly = uint32(3988292384);                 % 0xEDB88320
        for i = 0:255
            r = uint32(i);
            for j = 1:8
                if bitand(r, uint32(1))
                    r = bitxor(bitshift(r, -1), poly);
                else
                    r = bitshift(r, -1);
                end
            end
            T(i + 1) = r;
        end
    end
    c = uint32(4294967295);                        % 0xFFFFFFFF
    bytes = uint8(bytes(:));
    for i = 1:numel(bytes)
        idx = bitand(bitxor(c, uint32(bytes(i))), uint32(255));
        c = bitxor(bitshift(c, -8), T(double(idx) + 1));
    end
    c = bitxor(c, uint32(4294967295));
end
