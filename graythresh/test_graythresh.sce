exec("graythresh.sce", -1);

tests_run = 0;
tests_failed = 0;

function report(name, passed, msg)
    if passed then
        printf("PASS: %s\n", name);
    else
        printf("FAIL: %s -> %s\n", name, msg);
    end
endfunction

// empty inputs should blow up with an error
tests_run = tests_run + 1;
try
    graythresh([]);
    tests_failed = tests_failed + 1;
    report("empty image error", %f, "no error thrown");
catch
    report("empty image error", %t, "");
end

// hypermatrices not allowed
tests_run = tests_run + 1;
try
    graythresh(rand(2, 2, 2));
    tests_failed = tests_failed + 1;
    report("non-2D input error", %f, "no error thrown");
catch
    report("non-2D input error", %t, "");
end

tests_run = tests_run + 1;
try
    graythresh([0 %nan; 0 1]);
    tests_failed = tests_failed + 1;
    report("NaN rejected", %f, "no error thrown");
catch
    report("NaN rejected", %t, "");
end

tests_run = tests_run + 1;
try
    graythresh([0 %inf; 0 1]);
    tests_failed = tests_failed + 1;
    report("Inf rejected", %f, "no error thrown");
catch
    report("Inf rejected", %t, "");
end

// solid block images should just return 0 
tests_run = tests_run + 1;
try
    t5 = graythresh(0.7 * ones(15, 15));
    pass5 = (abs(t5 - 0) < 1e-15);
    if pass5 == %f then
        tests_failed = tests_failed + 1;
    end
    report("constant image returns 0", pass5, "expected 0");
catch
    tests_failed = tests_failed + 1;
    report("constant image returns 0", %f, "crash");
end

// exactly two colors shortcut
tests_run = tests_run + 1;
try
    img6 = [zeros(10, 10), ones(10, 10)];
    t6 = graythresh(img6);
    pass6 = (abs(t6 - 0.5) < 1e-12);
    if pass6 == %f then
        tests_failed = tests_failed + 1;
    end
    report("two unique values midpoint", pass6, "expected 0.5");
catch
    tests_failed = tests_failed + 1;
    report("two unique values midpoint", %f, "crash");
end

// test a legit 0-255 scaling with multiple stripes
tests_run = tests_run + 1;
try
    img7 = zeros(12, 24);
    img7(:, 9:16)  = 128;
    img7(:, 17:24) = 255;
    t7 = graythresh(img7);
    pass7 = (t7 > 0 & t7 < 1);
    if pass7 == %f then
        tests_failed = tests_failed + 1;
    end
    report("uint8 multi-level Otsu", pass7, "expected 0-1 range");
catch
    tests_failed = tests_failed + 1;
    report("uint8 multi-level Otsu", %f, "crash");
end

printf("\nTotal: %d, Passed: %d, Failed: %d\n", tests_run, tests_run - tests_failed, tests_failed);
if tests_failed == 0 then
    printf("OVERALL: PASS\n");
else
    printf("OVERALL: FAIL\n");
end
