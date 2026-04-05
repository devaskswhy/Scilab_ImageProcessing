function [B] = imresize(A, target_sz, method)
    // resizes images using either nearest neighbor or bilinear math
    
    [lhs, rhs] = argn();
    if rhs < 2 | rhs > 3 then
        error("imresize: Expected 2 or 3 input arguments.");
    end
    if lhs > 1 then
        error("imresize: Too many output arguments.");
    end

    // default to bilinear if they don't specify
    if rhs == 2 then
        method = "bilinear";
    end

    if isempty(A) then
        error("imresize: Input image is empty.");
    end

    // needs to be a real number matrix
    if isreal(A) == %f then
        error("imresize: Input image must be real-valued.");
    end
    if (type(A) <> 1) & (inttype(A) == 0) then
        error("imresize: Input image must be a numeric matrix.");
    end

    szA = size(A);
    dims = length(szA);
    if dims == 2 then
        M = szA(1);
        N = szA(2);
        chans = 1;
    elseif dims == 3 then
        if szA(3) <> 3 then
            error("imresize: For 3-D input, the third dimension must be 3 (RGB).");
        end
        M = szA(1);
        N = szA(2);
        chans = 3;
    else
        error("imresize: Input must be 2-D or 3-D (MxNx3).");
    end

    // save the original type so we can cast back later
    orig_cls = typeof(A);

    if type(method) <> 10 then
        error("imresize: Interpolation method must be a string.");
    end
    method = convstr(method, "l");
    if method <> "nearest" & method <> "bilinear" then
        error("imresize: Supported methods are ''nearest'' and ''bilinear''.");
    end

    if type(target_sz) <> 1 & inttype(target_sz) == 0 then
        error("imresize: Second argument must be numeric.");
    end
    if isreal(target_sz) == %f then
        error("imresize: Second argument must be real-valued.");
    end
    if isempty(target_sz) then
        error("imresize: Second argument cannot be empty.");
    end

    // figure out if they passed a scale multiplier or raw dimensions
    v = matrix(double(target_sz), 1, -1);
    if length(v) == 1 then
        sc = v(1);
        if sc <= 0 then
            error("imresize: Scale must be strictly positive.");
        end
        if sc == 1 then
            B = A;
            return;
        end
        out_rows = max(1, round(M * sc));
        out_cols = max(1, round(N * sc));
    elseif length(v) == 2 then
        out_rows = round(v(1));
        out_cols = round(v(2));
        if out_rows <= 0 | out_cols <= 0 then
            error("imresize: Requested output size must be positive after rounding.");
        end
        if out_rows == M & out_cols == N then
            B = A;
            return;
        end
    else
        error("imresize: Second argument must be a scalar scale or 1x2 size vector.");
    end

    // allocate processing buffer
    if chans == 1 then
        out_dbl = zeros(out_rows, out_cols);
    else
        out_dbl = zeros(out_rows, out_cols, chans);
    end

    for ch = 1:chans
        if chans == 1 then
            src = double(A);
        else
            src = double(A(:, :, ch));
        end

        if method == "nearest" then
            // loop over every pixel - slow but clear
            // mapping backward to find the nearest source pixel
            for i = 1:out_rows
                src_i = round(i * (M / out_rows));
                for j = 1:out_cols
                    src_j = round(j * (N / out_cols));
                    
                    // clamp inside the bounds so we dont pull a zero index
                    si = min(max(src_i, 1), M);
                    sj = min(max(src_j, 1), N);
                    
                    if chans == 1 then
                        out_dbl(i, j) = src(si, sj);
                    else
                        out_dbl(i, j, ch) = src(si, sj);
                    end
                end
            end
        else
            for i = 1:out_rows
                sr = i * (M / out_rows);
                for j = 1:out_cols
                    sc = j * (N / out_cols);
                    
                    // finding the 4 neighbors for weighted average
                    srC = min(max(sr, 1), M);
                    scC = min(max(sc, 1), N);
                    y1 = floor(srC);
                    x1 = floor(scC);
                    
                    if y1 < 1 then y1 = 1; end
                    if x1 < 1 then x1 = 1; end
                    
                    y2 = min(y1 + 1, M);
                    x2 = min(x1 + 1, N);
                    wy = srC - y1;
                    wx = scC - x1;
                    
                    f00 = src(y1, x1);
                    f10 = src(y1, x2);
                    f01 = src(y2, x1);
                    f11 = src(y2, x2);
                    
                    val = (1 - wx) * (1 - wy) * f00 + wx * (1 - wy) * f10 + (1 - wx) * wy * f01 + wx * wy * f11;
                    
                    if chans == 1 then
                        out_dbl(i, j) = val;
                    else
                        out_dbl(i, j, ch) = val;
                    end
                end
            end
        end
    end

    // forcing everything back to integer wrappers 
    // octave does this differently, we have to clamp manually here
    if orig_cls == "constant" then
        B = out_dbl;
    elseif orig_cls == "uint8" then
        B = uint8(min(255, max(0, round(out_dbl))));
    elseif orig_cls == "int8" then
        B = int8(max(-128, min(127, round(out_dbl))));
    elseif orig_cls == "uint16" then
        B = uint16(min(65535, max(0, round(out_dbl))));
    elseif orig_cls == "int16" then
        B = int16(max(-32768, min(32767, round(out_dbl))));
    elseif orig_cls == "uint32" then
        B = uint32(max(0, min(4294967295, round(out_dbl))));
    elseif orig_cls == "int32" then
        B = int32(max(-2147483648, min(2147483647, round(out_dbl))));
    else
        error("imresize: Unsupported input type for output casting.");
    end
endfunction
