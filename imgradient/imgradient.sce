function [Gmag, Gdir] = imgradient(I, method)
    // edge detection returning both strength and angles
    // Gdir is in degrees because radians are annoying to read

    [lhs, rhs] = argn();
    if rhs < 1 | rhs > 2 then
        error("imgradient: Expected 1 or 2 input arguments.");
    end
    if lhs < 1 | lhs > 2 then
        error("imgradient: Expected 1 or 2 output arguments.");
    end
    if rhs == 1 then
        method = "sobel";
    end

    if isempty(I) then
        error("imgradient: Input image is empty.");
    end

    if isreal(I) == %f then
        error("imgradient: Input image must be real-valued.");
    end
    if (type(I) <> 1) & (inttype(I) == 0) then
        error("imgradient: Input must be a numeric matrix or integer image.");
    end

    if type(method) <> 10 then
        error("imgradient: method must be a string.");
    end
    method = convstr(method, "l");

    // squash RGB to flat grayscale using ITU-R standards
    sz = size(I);
    if length(sz) == 3 then
        if sz(3) <> 3 then
            error("imgradient: 3-D input must be MxNx3 RGB for auto grayscale.");
        end
        R = double(I(:, :, 1));
        G = double(I(:, :, 2));
        B = double(I(:, :, 3));
        
        // bring down 255 ints to a safe scale
        if type(I) == 8 then
            R = R ./ 255;
            G = G ./ 255;
            B = B ./ 255;
        end
        w_img = 0.299 * R + 0.587 * G + 0.114 * B;
    elseif length(sz) == 2 then
        w_img = I;
    else
        error("imgradient: Input must be 2-D grayscale or MxNx3 RGB.");
    end

    if type(w_img) == 8 | (length(sz) == 3 & type(I) == 8) then
        if length(sz) == 2 then
            w_img = double(w_img) ./ 255;
        end
    else
        w_img = double(w_img);
        if min(w_img) < 0 | max(w_img) > 1 then
            error("imgradient: Double image values must lie in [0, 1].");
        end
    end

    [M, N] = size(w_img);

    // quick out for fake 1x1 matrices
    if M == 1 & N == 1 then
        Gmag = 0;
        if lhs >= 2 then
            Gdir = 0;
        end
        return;
    end

    if method == "sobel" then
        Kx = [-1 0 1; -2 0 2; -1 0 1];
        Ky = [-1 -2 -1; 0 0 0; 1 2 1];
    elseif method == "prewitt" then
        Kx = [-1 0 1; -1 0 1; -1 0 1];
        Ky = [-1 -1 -1; 0 0 0; 1 1 1];
    elseif method == "central" then
        Kx = [-1 0 1];
        Ky = [-1; 0; 1];
    elseif method == "intermediate" then
        Kx = [0 1; -1 0];
        Ky = [1 0; 0 -1];
    else
        error("imgradient: Unknown method. Valid: sobel, prewitt, central, intermediate.");
    end

    // build a padded border of zeros around the image
    // took me a while to get the math right here
    kh = size(Kx, 1);
    kw = size(Kx, 2);
    ky_h = size(Ky, 1);
    ky_w = size(Ky, 2);
    
    pad_top = max(floor(kh / 2), floor(ky_h / 2));
    pad_bot = max(kh - 1 - floor(kh / 2), ky_h - 1 - floor(ky_h / 2));
    pad_l = max(floor(kw / 2), floor(ky_w / 2));
    pad_r = max(kw - 1 - floor(kw / 2), ky_w - 1 - floor(ky_w / 2));

    tH = M + pad_top + pad_bot;
    tW = N + pad_l + pad_r;
    pad_img = zeros(tH, tW);
    pad_img((pad_top + 1):(pad_top + M), (pad_l + 1):(pad_l + N)) = w_img;

    Gx = zeros(M, N);
    Gy = zeros(M, N);
    
    // sweeping the kernels across the board
    for i = 1:M
        for j = 1:N
            px = pad_img(i:(i + kh - 1), j:(j + kw - 1));
            py = pad_img(i:(i + ky_h - 1), j:(j + ky_w - 1));
            Gx(i, j) = sum(sum(px .* Kx));
            Gy(i, j) = sum(sum(py .* Ky));
        end
    end

    // calculate strength and squish it to 0-1
    g_raw = sqrt(Gx .* Gx + Gy .* Gy);
    g_cap = max(g_raw);
    if g_cap > 0 then
        Gmag = g_raw ./ g_cap;
    else
        Gmag = zeros(M, N);
    end

    // compute pointing angle, but force flat spots to exactly 0 to avoid noise
    if lhs >= 2 then
        Gdir = zeros(M, N);
        for i = 1:M
            for j = 1:N
                if Gx(i, j) == 0 & Gy(i, j) == 0 then
                    Gdir(i, j) = 0;
                else
                    Gdir(i, j) = atan(Gy(i, j), Gx(i, j)) * (180 / %pi);
                end
            end
        end
    end
endfunction
