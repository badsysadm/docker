;; В Mes нет обхода каталогов. Список путей получен при распаковке исходников.
(mes-use-module (srfi srfi-13))
(load "/tools/run.scm")

(define flags (cdr (command-line)))
(define (use-source? path dir stem)
  (cond
   ((string-prefix? "src/complex/" path) #f)
   ((string-suffix? "/x86_64" dir)
    (not (or (equal? dir "src/math/x86_64") (equal? dir "src/fenv/x86_64")
             (equal? path "src/string/x86_64/memset.s"))))
   ((or (equal? dir "src/math") (equal? dir "src/fenv")
        (equal? path "src/string/memset.c")) #t)
   (else
    (let ((base (string-append dir "/x86_64/" stem)))
      (not (or (file-exists? (string-append base ".s"))
               (file-exists? (string-append base ".S"))
               (file-exists? (string-append base ".c"))))))))

(define (compile-all files)
  (let loop ((paths files) (objects '()) (dirs '()))
    (if (null? paths)
        (begin
          ;; Вектор аргументов Mes вмещает 1024 указателя.
          (with-output-to-file "/tmp/objects"
            (lambda () (for-each (lambda (obj) (display obj) (newline)) (reverse objects))))
          (run "tcc" "-ar" "rc" "lib/libc.a" "@/tmp/objects"))
        (let* ((path (car paths)) (slash (string-rindex path #\/))
               (dir (substring path 0 slash))
               (stem (string-drop-right (substring path (+ slash 1)) 2))
               (obj (string-append "obj/" dir "/" stem ".o")))
          (if (use-source? path dir stem)
              (begin
                (unless (member dir dirs) (run "mkdir" "-p" (string-append "obj/" dir)))
                (apply run "tcc" (append flags (list "-c" "-o" obj path)))
                (loop (cdr paths) (cons obj objects)
                      (if (member dir dirs) dirs (cons dir dirs))))
              (loop (cdr paths) objects dirs))))))

(define (read-paths)
  (let loop ((paths '()) (chars '()))
    (let ((c (read-char)))
      (cond
       ((eof-object? c) (reverse paths))
       ((eq? c #\newline) (loop (cons (list->string (reverse chars)) paths) '()))
       (else (loop paths (cons c chars)))))))
(compile-all (with-input-from-file "/src/sources" read-paths))
