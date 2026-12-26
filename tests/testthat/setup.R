# Never touch the user's own cache folder.
withr::local_options(cer.cache_dir = withr::local_tempdir(.local_envir = testthat::teardown_env()),
                     cer.cache_ttl = NULL, cer.timeout = NULL, .local_envir = testthat::teardown_env())
