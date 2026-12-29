(load "/steps/mes-0.28/build/run.scm")

(define (remove-tables grammar)
  (let ((prefix (string-append "module/nyacc/lang/c99/mach.d/" grammar)))
    (run "rm" (string-append prefix "-act.scm") (string-append prefix "-tab.scm"))))

(for-each remove-tables '("c99" "c99cx" "c99x" "cpp"))
(run "mes-m2" "-L" "module" "gen-cpp-files.scm")
(setenv "MES_ARENA" "32000000")
(run "mes-m2" "-L" "module" "gen-c99-files.scm")
(setenv "MES_ARENA" "20000000")
(run "mes-m2" "-L" "module" "gen-c99cx-files.scm")
