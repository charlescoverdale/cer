# Never touch the user's own folder of downloaded files, or use their settings.
withr::local_options(cer.cache_dir = withr::local_tempdir(.local_envir = testthat::teardown_env()),
                     cer.cache_ttl = NULL, cer.timeout = NULL, .local_envir = testthat::teardown_env())
