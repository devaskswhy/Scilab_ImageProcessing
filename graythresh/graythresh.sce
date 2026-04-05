function [thresh] = graythresh(I)
    // otsu thresholding, built to match octave's output format
    // returns a single double between 0 and 1

    [lhs, rhs] = argn();
    if rhs <> 1 then
        error("graythresh: Expected exactly one input argument.");
    end
    if lhs > 1 then
        error("graythresh: Too many output arguments.");
    end

    // bail out early if there's no data
    if isempty(I) then
        error("graythresh: Input image is empty.");
    end

    if ndims(I) <> 2 then
        error("graythresh: Input image must be a 2-D matrix.");
    end

    // scilab doesn't have a real uint8 so we check explicitly
    it = inttype(I);
    is_u8 = (it == 21);
    is_dbl = (it == 0) & (type(I) == 1);
    
    if (is_u8 == %f) & (is_dbl == %f) then
        error("graythresh: Input must be uint8 or double.");
    end
    if is_dbl & (isreal(I) == %f) then
        error("graythresh: Double input must be real-valued.");
    end

    // convert integer types to double so the math doesn't explode
    if type(I) == 8 then
      I = double(I);
      if max(I(:)) > 1 then
        I = I / 255;
      end
    end

    // same thing for plain arrays that act like 0-255 images
    if type(I) == 1 then
      if max(I(:)) > 1 then
        I = I / 255;
      end
    end

    if (sum(bool2s(isnan(I))) > 0) | (sum(bool2s(isinf(I))) > 0) then
        error("graythresh: Input must not contain NaN or Inf.");
    end

    Inorm = double(I);
    if min(Inorm) < 0 | max(Inorm) > 1 then
        error("graythresh: Intensities must be in [0, 1].");
    end

    // flat image check
    pixels = matrix(Inorm, -1, 1);
    u = unique(pixels);
    nUnique = length(u);

    // if it's completely solid color, threshold is just 0
    if nUnique == 1 then
        thresh = 0;
        return;
    end

    // exact edge case i bumped into: halfway point for binary images
    if nUnique == 2 then
        thresh = (u(1) + u(2)) / 2;
        return;
    end

    // build the 256 bucket histogram
    [nr, nc] = size(Inorm);
    h = zeros(1, 256);
    for r = 1:nr
       for c = 1:nc
        pval = double(Inorm(r, c)); 
        idx = floor(pval * 255) + 1;
        idx = max(1, min(256, idx));
        h(idx) = h(idx) + 1;
       end
     end

    nPix = sum(h);
    if nPix <= 0 then
        error("graythresh: Histogram is empty.");
    end
    p = h ./ nPix;

    levels = double(0:255);
    best_t = 1;
    max_var = -1;
    
    // search for the best separator
    for t = 1:255
        w0 = sum(p(1:t));
        w1 = sum(p((t + 1):256));

        if w0 <= 0 | w1 <= 0 then
            vars_between = 0;
        else
            mu0 = sum(levels(1:t) .* p(1:t)) / w0;
            mu1 = sum(levels((t + 1):256) .* p((t + 1):256)) / w1;
            vars_between = w0 * w1 * (mu0 - mu1)^2;
        end

        if vars_between > max_var then
            max_var = vars_between;
            best_t = t;
        end
    end

    // normalize down to 0-1 range to match octave's output
    thresh = best_t / 255;
endfunction
