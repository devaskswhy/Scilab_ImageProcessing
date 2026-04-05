# graythresh

## What it does
I wrote this to figure out the perfect cutoff point for turning a normal grayscale image into strict black and white. It scans the brightness of every pixel and picks a specific boundary line that cleanly separates the dark background objects from the bright foreground objects. 

## Calling Sequence
```scilab
thresh = graythresh(I)
```

## Parameters
### Input
| Parameter | Type | Description |
|-----------|------|-------------|
| I | double matrix | The picture you want to analyze. Even though it is a double, the numbers inside should strictly sit between `0` and `1`, or between `0` and `255`. |

### Output
| Parameter | Type | Description |
|-----------|------|-------------|
| thresh | double | The final recommended cutoff value, clamped to an absolute `0.0` to `1.0` range. |

## How it works
I based this on Otsu's mathematical method. First, I check how big the numbers are inside the matrix. Scilab handles type casting differently than other languages, so if I spot values above `1`, I just assume the user gave me a `0-255` image and divide everything by 255 to keep the math uniform.

If I get a completely flat blank image, I force it to return `0`. If there are exactly two colors present, I skip the expensive math and just return the dead center between them. 

For normal photographs, I build a 256-slot histogram bucket system to tally up how many pixels share the exact same gray shade. I then run a massive loop testing every possible threshold from 1 to 255. I calculate the statistical variance between the group of pixels falling below my guess and the group falling above it. Whichever guess produces the highest variance score is the winner, because mathematically, that means the two groups are as distinct as possible. I divide that winner by 255 to hand back a normalized result.

## Test Cases

### Test 1 — Basic small matrix
- Input: `[0.1 0.9; 0.2 0.8]`
- Expected Output: `0.2039216`
- What this checks: Standard proper behavior for decimal arrays strictly mapped inside the 0.0 to 1.0 bounds.

### Test 2 — Exactly two colors
- Input: `[zeros(10,10), ones(10,10)]`
- Expected Output: `0.5`
- What this checks: It triggers my shortcut logic that bypasses the complex histogram math entirely when only two intensities exist.

### Test 3 — Triple horizontal stripes
- Input: A custom matrix with equal blocks of `0`, `128`, and `255`.
- Expected Output: `0.0039216`
- What this checks: Ensures the variance loop handles staggered distributions of extreme and middle values accurately without crashing.

### Test 4 — Flat solid color block
- Input: `ones(5,5)`
- Expected Output: `0`
- What this checks: Proves the script won't throw a divide-by-zero error when the pixel variance is totally flat.

### Test 5 — Accidental empty input
- Input: `[]`
- Expected Output: `error`
- What this checks: Hard stops the code before it tries to build a bizarre histogram out of an empty memory block.

## Dependencies
- Just core Scilab built-ins like `ndims` and `unique`. 

## Known Differences from Octave
Octave has a dedicated runtime for handling pure `uint8` image types natively, which makes things easy. I couldn't lean on that, so my version has to aggressively force `double` arrays into a standardized format on the fly to get the math to match. 

## Gotchas / Things I noticed while testing
While messing around with this, my biggest headache was the `0-1` versus `0-255` scale mixups. Because my script auto-detects based on the maximum pixel value, throwing an image meant to be `0-1` that happens to have a weird bad pixel hitting `1.5` will trick the script into dividing everything by 255, completely ruining your threshold. Also, occasionally two perfectly good threshold guesses tie for the max variance. I hardcoded a break to always grab the first one it hits, so my answers match my professor's Octave scripts identically.
