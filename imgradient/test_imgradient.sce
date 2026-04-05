exec("imgradient.sce", -1);

tests_run = 0;
tests_failed = 0;

function report(name, passed, detail)
    if passed then
        printf("PASS: %s\n", name);
    else
        printf("FAIL: %s -> %s\n", name, detail);
    end
endfunction

img_patch = [0 0 0 0; 0 1 1 0; 0 1 1 0; 0 0 0 0];

// empty inputs need to error out immediately
tests_run = tests_run + 1;
try
    imgradient([]);
    tests_failed = tests_failed + 1;
    report("empty input", %f, "didnt throw");
catch
    report("empty input", %t, "");
end

// isolated pixel test
tests_run = tests_run + 1;
try
    [Gm2, Gd2] = imgradient(0.5);
    pass2 = (Gm2 == 0) & (Gd2 == 0) & (length(Gm2) == 1);
    if pass2 == %f then
        tests_failed = tests_failed + 1;
    end
    report("tiny 1x1 image", pass2, "wrong output");
catch
    tests_failed = tests_failed + 1;
    report("tiny 1x1 image", %f, "crash");
end

// making sure the norm logic divides correctly
tests_run = tests_run + 1;
try
    [Gm3, Gd3] = imgradient(img_patch, "sobel");
    pass3 = (min(Gm3) >= 0) & (max(Gm3) <= 1) & (abs(max(Gm3) - 1) < 1e-12);
    if pass3 == %f then
        tests_failed = tests_failed + 1;
    end
    report("magnitude caps at 1", pass3, "out of bounds");
catch
    tests_failed = tests_failed + 1;
    report("magnitude caps at 1", %f, "crash");
end

// atan testing
tests_run = tests_run + 1;
try
    [Gm4, Gd4] = imgradient(img_patch, "prewitt");
    pass4 = and(~isnan(Gd4) & ~isinf(Gd4)) & (min(Gd4) >= -180) & (max(Gd4) <= 180);
    if pass4 == %f then
        tests_failed = tests_failed + 1;
    end
    report("degrees translation", pass4, "weird trig values");
catch
    tests_failed = tests_failed + 1;
    report("degrees translation", %f, "crash");
end

// layered test to make sure grayscale converter works
tests_run = tests_run + 1;
try
    R5 = uint8(zeros(3, 3, 3));
    R5(:, :, 1) = 255;
    R5(:, :, 2) = 128;
    R5(:, :, 3) = 0;
    [Gm5, Gd5] = imgradient(R5, "central");
    pass5 = and(size(Gm5) == [3, 3]) & and(size(Gd5) == [3, 3]);
    if pass5 == %f then
        tests_failed = tests_failed + 1;
    end
    report("rgb breakdown", pass5, "wrong sizes");
catch
    tests_failed = tests_failed + 1;
    report("rgb breakdown", %f, "crash");
end

tests_run = tests_run + 1;
try
    imgradient(img_patch, "roberts");
    tests_failed = tests_failed + 1;
    report("typo filter name", %f, "didnt throw");
catch
    report("typo filter name", %t, "");
end

// making sure it correctly ditches the angle math if unassigned
tests_run = tests_run + 1;
try
    Gm7 = imgradient(img_patch, "intermediate");
    pass7 = and(size(Gm7) == size(img_patch));
    if pass7 == %f then
        tests_failed = tests_failed + 1;
    end
    report("skip atan2 block", pass7, "bad dims");
catch
    tests_failed = tests_failed + 1;
    report("skip atan2 block", %f, "crash");
end

printf("\nTotal: %d, Passed: %d, Failed: %d\n", tests_run, tests_run - tests_failed, tests_failed);
if tests_failed == 0 then
    printf("OVERALL: PASS\n");
else
    printf("OVERALL: FAIL\n");
end
