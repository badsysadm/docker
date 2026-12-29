(mes-use-module (srfi srfi-13))

(define (contents path)
  (with-input-from-file path (lambda () (read-string))))

(define (replace text path)
  (let* ((old (contents (string-append path ".before")))
         (new (contents (string-append path ".after")))
         (start (string-contains text old)))
    (unless (and start (positive? (string-length old)))
      (display path (current-error-port))
      (newline (current-error-port))
      (exit 1))
    (string-append (string-take text start) new
                   (string-drop text (+ start (string-length old))))))

(define (patch file . changes)
  (let loop ((text (contents file)) (rest changes))
    (if (null? rest)
        (with-output-to-file file (lambda () (display text)))
        (loop (replace text (car rest)) (cdr rest)))))

(patch "tcc-0.9.26-1147-gee75a10c/x86_64-gen.c"
       "/src/patches/x86_64-gen.c-1"
       "/src/patches/x86_64-gen.c-2"
       "/src/patches/x86_64-gen.c-3")
(patch "tcc-0.9.26-1147-gee75a10c/tcctools.c"
       "../patches/remove-fileopen" "../patches/addback-fileopen")
(patch "mes-0.28/lib/linux/x86_64-mes-gcc/_exit.c" "/src/patches/_exit.c")
