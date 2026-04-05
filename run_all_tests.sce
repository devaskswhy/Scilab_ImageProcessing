funcprot(0);

printf("====================================\n");
printf("   COMBINED TEST RESULTS SUMMARY    \n");
printf("====================================\n");

// ---- graythresh ----
cd('C:\WEB_PROJECTS\fosse_imageProcessing\graythresh')
exec('graythresh.sce', -1);
exec('test_graythresh.sce', -1);

// ---- imresize ----
cd('C:\WEB_PROJECTS\fosse_imageProcessing\imresize')
exec('imresize.sce', -1);
exec('test_imresize.sce', -1);

// ---- imgradient ----
cd('C:\WEB_PROJECTS\fosse_imageProcessing\imgradient')
exec('imgradient.sce', -1);
exec('test_imgradient.sce', -1);

printf("====================================\n");
printf("        ALL TESTS COMPLETE          \n");
printf("====================================\n");