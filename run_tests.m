% RUN TESTS
%
% Automatic checks for every building block and for both methods. Prints
% PASS or FAIL for each check and raises an error if any of them failed.
%
% Usage (from the project folder):  >> run_tests
%
function run_tests()
    root = fileparts(mfilename('fullpath'));
    addpath(fullfile(root, 'src'));
    imgdir = fullfile(root, 'images');

    tests = {
        'Gray code round trip, all 256 values',        @t_gray_roundtrip
        'Gray neighbours differ in exactly one bit',   @t_gray_onebit
        'bit-plane split/merge round trip',            @t_bitplanes
        'scan orders row/col/snake round trip',        @t_scan
        'RLE round trip (random, all-0, all-1, 1 bit)',@t_rle
        'varint round trip (0, 127, 128, 2^20, ...)',  @t_varint
        'bit packing round trip (13 bits)',            @t_bits
        'Huffman lengths of textbook example',         @t_huff_lengths
        'Huffman round trip (many / one symbol)',      @t_huff_roundtrip
        'CRC-32 check value 0xCBF43926',               @t_crc
        'noisy plane never larger than raw + 1 byte',  @t_plane_bound
        'lossless exact on all test images',           @() t_lossless_images(imgdir)
        'lossless exact on edge cases',                @t_lossless_edge
        'lossless file save/load exact',               @() t_lossless_file(imgdir)
        'lossless compresses cameraman (CR > 1)',      @() t_lossless_cr(imgdir)
        'SVD: k grows with the target, 80 is rejected',@() t_svd_k(imgdir)
        'SVD: restored image is uint8, same size',     @() t_svd_range(imgdir)
        'SVD: full rank restores within 1 gray level', @t_svd_fullrank
        'SVD file save/load gives the same image',     @() t_svd_file(imgdir)
        'corrupted file is rejected (CRC)',            @() t_corrupt(imgdir)
        'bad magic number or version is rejected',     @() t_magic(imgdir)
    };

    ntests = size(tests, 1);
    npass = 0;
    for i = 1:ntests
        [name, check] = tests{i, :};
        try
            ok = check();
            msg = '';
        catch err
            ok = false;
            msg = ['  (' err.message ')'];
        end
        if ok
            fprintf('PASS  %s\n', name);
            npass = npass + 1;
        else
            fprintf('FAIL  %s%s\n', name, msg);
        end
    end
    fprintf('\n%d/%d tests passed\n', npass, ntests);
    if npass < ntests
        error('imc:tests', '%d of %d tests failed', ntests - npass, ntests);
    end
end

% ---------------------------------------------------------------- tests

function ok = t_gray_roundtrip()
    x = uint8(0:255);
    ok = isequal(gray_decode(gray_encode(x)), x);
end

function ok = t_gray_onebit()
    g = gray_encode(uint8(0:255));
    d = bitxor(g(1:end-1), g(2:end));
    nbits = arrayfun(@(v) sum(bitget(v, 1:8)), d);
    ok = all(nbits == 1);
end

function ok = t_bitplanes()
    rng(0);
    X = uint8(randi([0 255], 37, 53));
    ok = isequal(from_bitplanes(to_bitplanes(X)), X);
end

function ok = t_scan()
    rng(1);
    P = rand(7, 11) > 0.5;
    ok = true;
    for s = {'row', 'col', 'snake'}
        v = scan_plane(P, s{1});
        ok = ok && isequal(unscan_plane(v, 7, 11, s{1}), P);
    end
end

function ok = t_rle()
    rng(2);
    cases = {rand(1000, 1) > 0.5, false(500, 1), true(500, 1), true, ...
             [false(300, 1); true(1, 1); false(300, 1)]};
    ok = true;
    for i = 1:numel(cases)
        b = cases{i};
        [r, f] = rle_encode(b);
        ok = ok && isequal(rle_decode(r, f), b(:)) && sum(r) == numel(b);
    end
end

function ok = t_varint()
    v = [0 1 127 128 300 16383 16384 2^20 262144 2^31]';
    [w, used] = varint_decode([varint_encode(v); uint8([5 6 7])'], numel(v));
    ok = isequal(w, v) && used == numel(varint_encode(v));
    ok = ok && isequal(varint_encode([1 2 3]), uint8([1 2 3])');   % 1-byte values only
end

function ok = t_bits()
    b = logical([1 0 1 1 0 0 1 0 1 1 1 0 1])';
    ok = isequal(bytes2bits(bits2bytes(b), 13), b);
end

function ok = t_huff_lengths()
    L = huffman_lengths([5 9 12 13 16 45]);        % classic textbook example
    ok = isequal(L(:)', [4 4 3 3 3 1]) && abs(sum(2.^-L) - 1) < 1e-12;
end

function ok = t_huff_roundtrip()
    rng(3);
    r = randi(50, 2000, 1).^2;
    ok1 = isequal(huffman_decode(huffman_encode(r)), r);
    r1 = 7 * ones(10, 1);
    ok2 = isequal(huffman_decode(huffman_encode(r1)), r1);
    ok = ok1 && ok2;
end

function ok = t_crc()
    ok = crc32_bytes(uint8('123456789')) == uint32(3421780262);   % 0xCBF43926
end

function ok = t_plane_bound()
    rng(4);
    noise = rand(4096, 1) > 0.5;
    ok = numel(encode_plane(noise)) <= 1 + 4096 / 8;
end

function ok = t_lossless_images(imgdir)
    files = dir(fullfile(imgdir, '*.png'));
    assert(~isempty(files), 'no test images in images/');
    ok = true;
    for i = 1:numel(files)
        X = to_gray_uint8(imread(fullfile(imgdir, files(i).name)));
        for g = [true false]
            for s = {'row', 'col', 'snake'}
                Y = lossless_restore(lossless_compress(X, g, s{1}));
                if ~isequal(X, Y)
                    fprintf('      mismatch: %s gray=%d scan=%s\n', files(i).name, g, s{1});
                    ok = false;
                end
            end
        end
    end
end

function ok = t_lossless_edge()
    rng(5);
    cases = {zeros(64, 'uint8'), 255 * ones(32, 48, 'uint8'), ...
             uint8(randi([0 255], 1, 300)), uint8(randi([0 255], 300, 1)), ...
             uint8(randi([0 255], 257, 131)), uint8(7)};
    ok = true;
    for i = 1:numel(cases)
        X = cases{i};
        ok = ok && isequal(lossless_restore(lossless_compress(X)), X);
    end
end

function ok = t_lossless_file(imgdir)
    X = to_gray_uint8(imread(fullfile(imgdir, 'cameraman.png')));
    f = [tempname '.gbp'];
    save_compressed(f, lossless_compress(X));
    Y = lossless_restore(load_compressed(f));
    delete(f);
    ok = isequal(X, Y);
end

function ok = t_lossless_cr(imgdir)
    X = to_gray_uint8(imread(fullfile(imgdir, 'cameraman.png')));
    ok = compression_ratio(X, lossless_compress(X)) > 1;
end

function ok = t_svd_k(imgdir)
    X = to_gray_uint8(imread(fullfile(imgdir, 'cameraman.png')));
    s = svd(double(X));
    k = arrayfun(@(q) choose_rank(s, q), [0.6 0.7 0.8 0.9]);
    ok = all(diff(k) > 0) && strcmp(error_id(@() svd_compress(X, 80)), 'imc:quality');
end

function ok = t_svd_range(imgdir)
    X = to_gray_uint8(imread(fullfile(imgdir, 'odd_size.png')));
    Y = svd_restore(svd_compress(X, 0.8));
    ok = isa(Y, 'uint8') && isequal(size(Y), size(X));
end

function ok = t_svd_fullrank()
    rng(6);
    X = uint8(randi([0 255], 40, 25));
    Y = svd_restore(svd_compress(X, 1, false));
    ok = max(abs(double(Y(:)) - double(X(:)))) <= 1;
end

function ok = t_svd_file(imgdir)
    X = to_gray_uint8(imread(fullfile(imgdir, 'cameraman.png')));
    ok = true;
    for quant = [true false]
        C = svd_compress(X, 0.7, quant);
        f = [tempname '.svdc'];
        save_compressed(f, C);
        C2 = load_compressed(f);
        delete(f);
        ok = ok && isequal(svd_restore(C), svd_restore(C2));
    end
end

function ok = t_corrupt(imgdir)
    X = to_gray_uint8(imread(fullfile(imgdir, 'smooth.png')));
    bytes = serialize_compressed(lossless_compress(X));
    bytes(60) = bitxor(bytes(60), uint8(1));       % flip one bit
    ok = strcmp(error_id(@() deserialize_compressed(bytes)), 'imc:crc');
end

function ok = t_magic(imgdir)
    X = to_gray_uint8(imread(fullfile(imgdir, 'smooth.png')));
    bytes = serialize_compressed(svd_compress(X, 0.8));
    magic = bytes;
    magic(2) = uint8('X');
    version = bytes;
    version(17) = 2;                               % first byte of HEAD
    version(37:40) = u32(crc32_bytes(version(13:36)));   % with a valid CRC
    ok = strcmp(error_id(@() deserialize_compressed(magic)), 'imc:magic') && ...
         strcmp(error_id(@() deserialize_compressed(version)), 'imc:version');
end

% --------------------------------------------------------------- helper

% Runs a function and returns the identifier of the error it raises
% ('' if it runs without an error).
function id = error_id(fh)
    id = '';
    try
        fh();
    catch err
        id = err.identifier;
    end
end
