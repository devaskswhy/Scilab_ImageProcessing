# imgradient

## What it does
This is my edge-detection tool. If you give it a photo, it scans for sharp lines where colors suddenly jump from dark to light. It spits out two different heatmaps: one showing exactly where the most intense edges are located, and another explaining what geometric angle they are facing.

## Calling Sequence
```scilab
Gmag = imgradient(I)
[Gmag, Gdir] = imgradient(I)
[Gmag, Gdir] = imgradient(I, method)
```

## Parameters
### Input
| Parameter | Type | Description |
|-----------|------|-------------|
| I | 2-D or 3-D matrix | A raw picture matrix. If it's 3-D RGB, I force it down to black-and-white internally. |
| method | string | Core math style you want: `'sobel'`, `'prewitt'`, `'central'`, or `'intermediate'`. Defaults to `'sobel'` if left blank. |

### Output
| Parameter | Type | Description |
|-----------|------|-------------|
| Gmag | double matrix | The intensity of the detected edge at every pixel. I crush the numbers down to always live cleanly between `0` and `1`. |
| Gdir | double matrix | The literal pointing angle of the edge, translated to degrees (`-180` to `180`). |

## How it works
The math here relies on sliding a tiny numerical grid (a kernel) across every single pixel in the photo. One kernel is designed to detect vertical smudges, creating a horizontal map (`Gx`). Another detects horizontal smudges, making a vertical map (`Gy`).

I wrote a strict correlation loop to slide these grids. To stop the kernels from trying to read pixels that don't exist outside the borders of the image, the code pads the outside edges with a thick frame of `0`s beforehand. 

If I'm handed an RGB color image, multiplying matrices against three different color layers gets disgusting fast. I automatically squash it into a grayscale matrix using the broadcast ITU-R `0.299*R + 0.587*G + 0.114*B` standard first.

After building `Gx` and `Gy`, I combine them using the Pythagorean theorem (`sqrt(Gx^2 + Gy^2)`) to get the total edge magnitude. Some kernels create giant raw numbers, so I find the biggest number in the result and divide everything by it to force a clean `[0, 1]` scale. To figure out the angle, I use `atan2(Gy, Gx)` and immediately multiply by `180 / pi` so human beings can actually read it as degrees.

## Test Cases

### Test 1 — Heavy Sobel testing
- Input: `[1/9 2/9 3/9; 4/9 5/9 6/9; 7/9 8/9 9/9]` using `'sobel'`.
- Expected Output: 
  `Gmag` must be exactly `[0.585 0.773 0.712; 0.996 0.936 0.996; 0.914 0.773 1.0]`
  `Gdir` must be exactly `[55.3 73.3 117.9; 41.99 71.57 138.01; -31.76 -73.3 -141.01]`
- What this checks: It proves the default Sobel `[-1 0 1; -2 0 2; -1 0 1]` kernels cleanly identify diagonal slopes with exact precision.

### Test 2 — Hard Prewitt comparison
- Input: The exact same `1/9` to `9/9` matrix, but swapped to `'prewitt'`.
- Expected Output: 
  `Gmag` hits `[0.594 0.808 0.679; 1.0 0.988 1.0; 0.823 0.808 0.887]`
  `Gdir` hits `[52.13 75.07 122.47; 38.66 71.57 141.34; -34.7 -75.07 -139.76]`
- What this checks: Shows how flattening the corner weights mathematically impacts edge detection geometry. 

### Test 3 — Meaningless 1x1 image
- Input: `[0.5]`
- Expected Output: `Gmag = 0`, `Gdir = 0`.
- What this checks: Confirms my padding and loop limits don't break when sliding a 3x3 kernel over a microscopic 1x1 image.

### Test 4 — Garbage string inputs
- Input: `imgradient(I, 'nonsense')`
- Expected Output: `error` with a custom message.
- What this checks: Dumps execution and warns the user if they misspell the filter name.

### Test 5 — Skipping angle math
- Input: `Gmag = imgradient(I)`
- Expected Output: Just returns the `[0, 1]` magnitude map matrix. 
- What this checks: Validates whether the `argn()` function checker is working to bypass the expensive `atan2` trigonometry block if you just want intensities.

## Dependencies
- Standard built-in Scilab environment math (`atan2`), and argument polling (`argn`). 

## Known Differences from Octave
Octave can be pretty lazy here and just spits out raw, massive sum values for gradients. I decided to deviate slightly from their output and forcibly normalize my `Gmag` array to top out perfectly at `1.0`. It means our visual outputs are easier to plot cleanly compared to Octave out-of-the-box.

## Gotchas / Things I noticed while testing
Padding the borders correctly took me way longer than I care to admit. Because the sliding window needs floor zeros on different edges depending on kernel dimensions, getting the padding math exactly right is brutal or else the entire detected image gets awkwardly nudged a pixel to the left or right. I also learned that `atan2` goes totally haywire if both inputs are a solid `0`. I had to write an intercept rule to force absolute black pixels to just say `0` degrees, otherwise my matrices got flooded with weird glitches.
