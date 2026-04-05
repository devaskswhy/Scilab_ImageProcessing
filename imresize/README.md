# imresize

## What it does
I needed a way to stretch or shrink pictures, so I built this. You hand it an image and a target size (either a multiplier or raw pixel dimensions), and it fakes the missing pixels or squashes the existing ones to make it fit, using some basic interpolation math.

## Calling Sequence
```scilab
B = imresize(A, scale)
B = imresize(A, [rows cols])
B = imresize(A, scale, method)
B = imresize(A, [rows cols], method)
```

## Parameters
### Input
| Parameter | Type | Description |
|-----------|------|-------------|
| A | 2-D or 3-D matrix | The source image. Fine to pass either flat grayscale matrices or deep 3-layer RGB images. |
| scale | double | A basic positive multiplier. A scale of `2` doubles the width and height, `0.5` halves them. |
| [rows cols] | integer array | Exact boundaries. If you want a 300x400 output image, you strictly pass `[300 400]`. |
| method | string | Choose between `'nearest'` (blocky but fast) or `'bilinear'` (smooth but slower). Defaults to `'bilinear'`. |

### Output
| Parameter | Type | Description |
|-----------|------|-------------|
| B | matched to input | The brand new resized image array, kept perfectly in whatever data type `A` was originally. |

## How it works
Instead of pushing pixels forward into a blank canvas, I do the reverse. I loop through every single coordinate in the target image canvas and map it backward to find where it "belongs" on the original photo. 

If you ask for `'nearest'`, I literally just round that decimal backward coordinate to the closest solid whole integer and copy the color found there. 

If you let it default to `'bilinear'`, things get trickier. The backward coordinate usually lands floating between four real pixels. I grab all four neighbors and calculate a weighted average depending on exactly how close the floating point is to each corner. 

Everything under the hood is crunched in `double` precision so I don't lose color details. Right before returning the data, I check what data type you started with. If you handed me round `uint8` integers originally, I violently clamp and round the floats to prevent any out-of-bounds integer overflow explosions.

## Test Cases

### Test 1 — Clean 2x scale
- Input: `imresize([1 2; 3 4], 2, 'nearest')`
- Expected Output: `[1 1 2 2; 1 1 2 2; 3 3 4 4; 3 3 4 4]`
- What this checks: Verifies the nearest neighbor algorithm strictly duplicates rows and columns without trying to blend them.

### Test 2 — Extreme shrinking
- Input: `imresize([1 2; 3 4], 0.5, 'bilinear')`
- Expected Output: `[4]`
- What this checks: Proves the continuous coordinate math successfully squashes an entire grid down into a massive single pixel average.

### Test 3 — Weird fractional boundaries
- Input: `imresize([1 2; 3 4], [3 3], 'bilinear')`
- Expected Output: `[1, 1.333, 2; 1.667, 2, 2.667; 3, 3.333, 4]`
- What this checks: The exact decimal percentages when doing a 4-neighbor interpolation off an awkward grid alignment.

### Test 4 — Lazy identical scaling
- Input: `imresize([9 9], 1)`
- Expected Output: Returns the exact same `[9 9]` matrix instantly.
- What this checks: Catches when scaling is redundant and aborts the heavy math completely to save CPU cycles.

### Test 5 — Illegal negative scaling
- Input: `imresize(A, -1)`
- Expected Output: `error`
- What this checks: Prevents the matrix from trying to allocate an array with illegal negative boundaries.

## Dependencies
- Pure intrinsic Scilab setups, heavily relying on `argn()` so the function knows if you skipped writing down a method string.

## Known Differences from Octave
If you run this side-by-side with Octave, the actual resizing pixels match perfectly. The main divergence is just background memory stuff. Scilab is way more unforgiving about dumping decimal values into strict integer wrappers, so I had to write my own manual data clamping block at the end.

## Gotchas / Things I noticed while testing
You really have to babysit the coordinate rounding here. A weird bug kept popping up where mapping an edge pixel backward would spit out an index of `0` or an index slightly larger than the photo boundaries, causing a crash. I had to staple clamping functions `max(1, index)` and `min(size, index)` all over the local array samplers. Also, if you randomly decide to ask for an output size of `[3.5, 4.2]`, my code forcibly rounds those out to integers first, otherwise the matrix construction breaks immediately.
