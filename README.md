# Image compression in MATLAB

Two grayscale image compressors, measured in real file bytes:

- **Lossless:** Gray code, bit-planes, run-length and Huffman coding. The image comes back bit for bit.
- **Lossy:** low-rank approximation with the SVD, stored with 8-bit factors.

**[Read the interactive article](https://med05g.github.io/research/image-compression/)** to see how each step works and try it on your own image.

![Bit-planes and SVD approximations of the test photo](docs/overview.png)

## Results

Test photo `cameraman.png`, 512 × 512 pixels, 262,144 bytes uncompressed:

| Method | File size (bytes) | Ratio | PSNR |
| --- | ---: | ---: | ---: |
| Bit-planes, plain binary | 170,837 | 1.53 | exact |
| Bit-planes, Gray code | 150,732 | 1.74 | exact |
| SVD, k = 161 | 166,896 | 1.57 | 36.8 dB |
| SVD, k = 82 | 85,052 | 3.08 | 31.5 dB |
| SVD, k = 20 | 20,820 | 12.59 | 24.6 dB |

Gray code saves 12% over plain binary (10% on the 256-pixel version used in the article). Standard codecs still do better on this photo: PNG is a little smaller, and JPEG beats the SVD at every size tested.

## Run

You need MATLAB R2019b or newer with the Image Processing Toolbox. In the project folder:

```matlab
run_tests     % 21 automatic checks
main_demo     % every experiment; tables and figures go to results/
```

No MATLAB? `run_tests` also works in GNU Octave after `pkg load image`.

## Compress your own image

```matlab
addpath src
X = to_gray_uint8(imread('photo.png'));

% lossless
save_compressed('photo.gbp', lossless_compress(X));
Y = lossless_restore(load_compressed('photo.gbp'));    % isequal(X, Y) is true

% lossy: keep 80% of the sum of the singular values
save_compressed('photo.svdc', svd_compress(X, 0.8));
Z = svd_restore(load_compressed('photo.svdc'));        % close to X
```

## Files

| Path | Contents |
| --- | --- |
| `src/` | one function per file: coders, SVD, file format |
| `images/` | test images |
| `main_demo.m` | all experiments |
| `run_tests.m` | automatic checks |

## Credits

By [Mohamed El Fellahi](https://med05g.github.io/) for the Image Processing course at ELTE, Budapest. The test photo is `camera` from scikit-image, by Lav Varshney (CC0). Code under the [MIT License](LICENSE).
