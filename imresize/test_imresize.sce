exec("imresize.sce", -1);

tests_run = 0;
tests_failed = 0;

function report(name, passed, detail)
    if passed then
        printf("PASS: %s\n", name);
    else
        printf("FAIL: %s -> %s\n", name, detail);
    end
endfunction

// empty inputs shouldn't pass
tests_run = tests_run + 1;
try
    imresize([], 2);
    tests_failed = tests_failed + 1;
    report("empty input", %f, "no error thrown");
catch
    report("empty input", %t, "");
end

// negative sizes are a hard no
tests_run = tests_run + 1;
A_base = [1 2; 3 4];
try
    imresize(A_base, 0);
    tests_failed = tests_failed + 1;
    report("zero scale", %f, "no error thrown");
catch
    report("zero scale", %t, "");
end

// if scale is 1 it should just return immediately
tests_run = tests_run + 1;
try
    B3 = imresize(A_base, 1, "nearest");
    pass3 = and(size(B3) == size(A_base)) & and(B3 == A_base);
    if pass3 == %f then
        tests_failed = tests_failed + 1;
    end
    report("scale 1 skip", pass3, "mismatch");
catch
    tests_failed = tests_failed + 1;
    report("scale 1 skip", %f, "crash");
end

// should auto-round weird fraction dimensions
tests_run = tests_run + 1;
try
    B4 = imresize(A_base, [3.2, 5.7]);
    sz4 = size(B4);
    pass4 = and(sz4 == [3 6]);
    if pass4 == %f then
        tests_failed = tests_failed + 1;
    end
    report("fraction dimensions", pass4, "wrong size");
catch
    tests_failed = tests_failed + 1;
    report("fraction dimensions", %f, "crash");
end

// trying out rgb layered splitting
tests_run = tests_run + 1;
try
    R5 = uint8(zeros(2, 2, 3));
    R5(:, :, 1) = [10 20; 30 40];
    R5(:, :, 2) = [1 2; 3 4];
    R5(:, :, 3) = [5 6; 7 8];
    B5 = imresize(R5, 2, "nearest");
    pass5 = and(size(B5) == [4 4 3]) & (typeof(B5) == "uint8");
    if pass5 == %f then
        tests_failed = tests_failed + 1;
    end
    report("RGB matrix routing", pass5, "failed type cast");
catch
    tests_failed = tests_failed + 1;
    report("RGB matrix routing", %f, "crash");
end

tests_run = tests_run + 1;
try
    B6 = imresize(A_base, 0.5, "nearest");
    pass6 = and(size(B6) == [1 1]);
    if pass6 == %f then
        tests_failed = tests_failed + 1;
    end
    report("nearest half shrink", pass6, "wrong size");
catch
    tests_failed = tests_failed + 1;
    report("nearest half shrink", %f, "crash");
end

// block random typos in the method name
tests_run = tests_run + 1;
try
    imresize(A_base, 2, "bicubic");
    tests_failed = tests_failed + 1;
    report("bad method typo", %f, "no error thrown");
catch
    report("bad method typo", %t, "");
end

printf("\nTotal: %d, Passed: %d, Failed: %d\n", tests_run, tests_run - tests_failed, tests_failed);
if tests_failed == 0 then
    printf("OVERALL: PASS\n");
else
    printf("OVERALL: FAIL\n");
end
