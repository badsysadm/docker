;; Значения простых переменных вычисляются при чтении, остальных — при обращении.
(define expanding '())
;; В пределах одной строки повторные ссылки на длинные списки исходников
;; не требуют повторного обхода каталогов.
(define cached #f)
(define (lookup name env)
  ;; Пустая ссылка $() в GCC_FOR_TARGET у Binutils даёт пустую строку.
  (if (zero? (string-length name)) "" (lookup-variable name env)))

(define (lookup-variable name env)
  (let ((local (assoc name env)) (entry (hash-ref variables name))
        (key (let ((frame (assoc 'call-key env)))
               (if (and frame (equal? name (cadr frame))) (cdr frame) name))))
    (cond
     (local (cdr local))
     ((and (= (string-length name) 2) (memq (string-ref name 0) '(#\@ #\< #\* #\^ #\+ #\% #\?))
           (memq (string-ref name 1) '(#\D #\F)))
      (join-items
       (map (lambda (word)
              (let ((slash (string-rindex word #\/)))
                (if (eq? (string-ref name 1) #\D)
                    (if slash (substring word 0 slash) ".")
                    (if slash (substring word (+ slash 1)) word))))
            (words (lookup (substring name 0 1) env))) " "))
     ((equal? name ".VARIABLES") (join-items (hash-map->list (lambda (k v) k) variables) " "))
     ((not entry) (or (getenv name) ""))
     ((eq? (car entry) 'simple) (cdr entry))
     ((and cached (null? env) (hash-ref cached name)) (hash-ref cached name))
     ((member key expanding) (fail "Рекурсивная переменная " name))
     (else
      (set! expanding (cons key expanding))
      (let ((result (expand-text (cdr entry) env)))
        (set! expanding (cdr expanding))
        (when (and cached (null? env) (> (string-length result) 1024))
          (hash-set! cached name result))
        result)))))

(define forced (make-hash-table 127))
(define (forced? key entry)
  (and entry (eq? entry (hash-ref forced key))))

(define (assign key op value force)
  (let* ((old (hash-ref variables key))
         (simple (or (eq? op 'simple)
                     (and (eq? op 'append) old (eq? (car old) 'simple)))))
    (unless (or (and (eq? op 'default) (or old (getenv key)))
                (and old (not force) (or (eq? (car old) 'command) (forced? key old))))
      (let ((s (cond (simple (expand-text value '()))
                     ((eq? op 'shell) (capture-output (expand-text value '()) #t))
                     ((eq? op 'immediate)
                      (join-items (string-split (expand-text value '()) #\$) "$$"))
                     (else value))))
        (hash-set! variables key
                   (cons (if simple 'simple 'recursive)
                         (if (and old (eq? op 'append))
                             (string-append (cdr old) " " s) s)))
        (when force (hash-set! forced key (hash-ref variables key)))))))

(define (capture-output cmd report? . args)
  (unless shell? (fail "Команда требует оболочки " cmd))
  (let* ((out '()) (path (string-append scratch ".out"))
         (status (apply invoke "/bin/sh" "-c"
                        (string-append "(\n" cmd "\n) >" path) "make" args)))
    (when report?
      (constant ".SHELLSTATUS" (number->string (if (zero? (logand status 127))
                                                  (quotient status 256) 255))))
    (split-lines (contents path) #\newline (lambda (s) (set! out (cons s out))))
    (join-items (reverse out) " ")))

(define (capture cmd)
  (capture-output cmd #f))

;; Передаём имена позиционными параметрами, не подставляя их в код оболочки.
(define (glob text)
  (capture-output "for f in $1; do if test -e \"$f\"; then printf '%s\\n' \"$f\"; fi; done" #f text))

(define (physical-name path)
  ;; В профиле 09 нет readlink. test -e исключает оборванные и циклические
  ;; ссылки, ls показывает адрес последней ссылки, cd -P раскрывает каталог.
  (capture-output
   "test -e \"$1\" || exit 0
if command -v readlink >/dev/null; then exec readlink -f \"$1\"; fi
p=$1
while test -L \"$p\"; do
  entry=$(ls -ld \"$p\") || exit 0
  target=${entry#*\" -> \"}
  test \"$target\" != \"$entry\" || exit 0
  case $target in
    /*) p=$target ;;
    *) p=${p%/*}/$target ;;
  esac
  test -e \"$p\" || exit 0
done
if test -d \"$p\"; then
  cd -P \"$p\" && pwd -P
else
  dir=${p%/*}
  cd -P \"${dir:-/}\" || exit 0
  dir=$(pwd -P)
  printf '%s/%s\\n' \"${dir%/}\" \"${p##*/}\"
fi"
   #f (if (string-prefix? "/" path) path (string-append (lookup "CURDIR" '()) "/" path))))

(define (raw-value key env)
  (let ((local (assoc key env)) (v (hash-ref variables key)))
    (cond (local (cdr local)) (v (cdr v)) (else (or (getenv key) "")))))

(define (stem pattern word)
  (let ((parts (cut pattern #\%)))
    (if parts
        (let ((start (string-length (car parts)))
              (end (- (string-length word) (string-length (cdr parts)))))
          (and (<= start end) (string-prefix? (car parts) word)
               (string-suffix? (cdr parts) word) (substring word start end)))
        (and (equal? pattern word) ""))))

(define (replace-stem pattern value)
  (let ((parts (cut pattern #\%)))
    (if parts (string-append (car parts) value (cdr parts)) pattern)))

(define (substitute from to text)
  (string-join
   (map (lambda (word)
          (let ((part (stem from word)))
            (if part (replace-stem to part) word))) (words text)) " "))

(define (matches patterns word)
  (and (pair? patterns)
       (or (stem (car patterns) word) (matches (cdr patterns) word))))

;; abspath нормализует путь без обращения к файловой системе и раскрытия ссылок.
(define (absolute-name path)
  (let ((full (if (string-prefix? "/" path) path
                  (string-append (lookup "CURDIR" '()) "/" path))))
    (let loop ((parts (string-split full #\/)) (out '()))
      (cond ((null? parts) (string-append "/" (join-items (reverse out) "/")))
            ((member (car parts) '("" ".")) (loop (cdr parts) out))
            ((equal? (car parts) "..") (loop (cdr parts) (if (pair? out) (cdr out) out)))
            (else (loop (cdr parts) (cons (car parts) out)))))))

(define (function name args env body)
  (define (ex x) (expand-text x env))
  (define (arg n) (if (< n (length args)) (ex (list-ref args n)) ""))
  (define (truth s) (not (equal? "" (string-trim-both s))))
  (cond
   ((equal? name "file")
    (let* ((spec (string-trim-both (arg 0)))
           (append? (string-prefix? ">>" spec))
           (path (if (> (string-length spec) 1) (trim (substring spec (if append? 2 1))) "")))
      (unless (truth path) (fail "Не указан файл " spec))
      (cond
       ((string-prefix? "<" spec)
        (if (file-exists? path)
            (let ((s (contents path)))
              (if (string-suffix? "\n" s) (string-drop-right s 1) s))
            ""))
       ((string-prefix? ">" spec)
        (let ((s (arg 1)))
          (define (emit)
            (when (pair? (cdr args))
              (display s)
              (unless (string-suffix? "\n" s) (newline))))
          (cond
           ((not append?) (write-contents path emit))
           (shell?
            ;; open-output-file в Mes всегда обрезает файл.
            (let ((tmp (string-append scratch ".append")))
              (write-contents tmp emit)
              (run "/bin/sh" "-c" "cat \"$1\" >> \"$2\"" "make" tmp path)))
           (else
            (let ((old (and (file-exists? path) (contents path))))
              (write-contents path (lambda () (when old (display old)) (emit))))))
          ""))
       (else (fail "Неизвестный режим файла " spec)))))
   ((equal? name "lastword")
    (let ((lst (words (arg 0)))) (if (null? lst) "" (car (reverse lst)))))
   ((member name '("or" "and"))
    (let loop ((rest args))
      (let ((s (ex (car rest))))
        (if (or (null? (cdr rest)) (equal? (equal? name "and") (equal? s "")))
            s (loop (cdr rest))))))
   ((equal? name "intcmp")
    (let ((a (string->number (string-trim-both (arg 0))))
          (b (string->number (string-trim-both (arg 1)))))
      (unless (and a b) (fail "Неверные аргументы intcmp " args))
      (cond ((< a b) (arg 2))
            ((and (= a b) (= (length args) 2)) (number->string a))
            ((or (= a b) (< (length args) 5)) (arg 3))
            (else (arg 4)))))
   ((equal? name "let")
    (let loop ((keys (words (arg 0))) (items (words (arg 1))) (scope env))
      (if (null? keys) (expand-text (caddr args) scope)
          (loop (cdr keys) (if (null? items) '() (cdr items))
                (acons (car keys) (cond ((null? (cdr keys)) (join-items items " "))
                                        ((null? items) "") (else (car items))) scope)))))
   ((equal? name "join")
    (let loop ((a (words (arg 0))) (b (words (arg 1))) (out '()))
      (cond ((null? a) (join-items (append (reverse out) b) " "))
            ((null? b) (join-items (append (reverse out) a) " "))
            (else (loop (cdr a) (cdr b) (cons (string-append (car a) (car b)) out))))))
   ((equal? name "realpath")
    (join-items (filter truth (map physical-name (words (arg 0)))) " "))
   ((equal? name "value") (raw-value (arg 0) env))
   ((equal? name "flavor")
    (let* ((key (arg 0)) (entry (hash-ref variables key)))
      (cond ((or (assoc key env) (and entry (eq? (car entry) 'simple))) "simple")
            ((or entry (getenv key)) "recursive")
            (else "undefined"))))
   ((equal? name "origin")
    (let* ((key (arg 0)) (binding (hash-ref variables key)))
      (cond ((not binding) (if (getenv key) "environment" "undefined"))
            ((forced? key binding) "override")
            ((eq? (car binding) 'command) "command line")
            ((eq? (car binding) 'default) "default")
            (else "file"))))
   ((equal? name "if") (if (truth (arg 0)) (arg 1) (arg 2)))
   ((equal? name "foreach")
    (let ((var (arg 0)) (body (caddr args)))
      (join-items (map (lambda (s) (expand-text body (acons var s env)))
                        (words (arg 1))) " ")))
   ((equal? name "call")
    ;; Рекурсивный call может вызывать ту же функцию с другими аргументами.
    (let ((frame (map ex args)))
      (let loop ((lst frame) (n 0) (bindings (acons 'call-key frame env)))
        (if (null? lst) (lookup (car frame) bindings)
            (loop (cdr lst) (+ n 1) (acons (number->string n) (car lst) bindings))))))
   ((equal? name "patsubst") (substitute (arg 0) (arg 1) (arg 2)))
   ((equal? name "subst")
    ;; В rpath-link glibc заменяет одиночный пробел на двоеточие.
    (let ((from (arg 0)) (to (arg 1)) (text (arg 2)))
      (if (equal? from "") (string-append text to)
          (let loop ((s text) (out '()))
            (let ((i (string-contains s from)))
              (if i (loop (substring s (+ i (string-length from)))
                          (cons to (cons (substring s 0 i) out)))
                  (apply string-append (reverse (cons s out)))))))))
   ((equal? name "findstring") (if (string-contains (arg 1) (arg 0)) (arg 0) ""))
   ((member name '("filter" "filter-out"))
    (let ((exact (make-hash-table 257)) (patterns '()) (out (equal? name "filter-out")))
      (for-each (lambda (w)
                  (if (pos w #\%) (set! patterns (cons w patterns))
                      (hash-set! exact w #t))) (words (arg 0)))
      (join-items (filter (lambda (w)
                            (eq? out (not (or (hash-ref exact w) (matches patterns w)))))
                          (words (arg 1))) " ")))
   ((member name '("addprefix" "addsuffix"))
    (let ((affix (arg 0)))
      (join-items (map (lambda (word)
                          (if (equal? name "addprefix") (string-append affix word)
                              (string-append word affix))) (words (arg 1))) " ")))
   ((member name '("dir" "notdir" "basename" "suffix"))
    (define (part word)
      (let ((slash (string-rindex word #\/)) (dot (string-rindex word #\.)))
        (cond
         ((equal? name "dir") (if slash (substring word 0 (+ slash 1)) "./"))
         ((equal? name "notdir") (if slash (substring word (+ slash 1)) word))
         ((equal? name "basename") (if (and dot (> dot (or slash -1))) (substring word 0 dot) word))
         (else (if (and dot (> dot (or slash -1))) (substring word dot) "")))))
    (join-items (map part (words (arg 0))) " "))
   ((equal? name "sort")
    (let ((lst (words (arg 0))))
      (write-contents (string-append scratch ".sort")
        (lambda () (for-each (lambda (s) (display s) (newline)) lst)))
      (capture (string-append "sort -u " scratch ".sort"))))
   ((equal? name "strip") (join-items (words (arg 0)) " "))
   ((equal? name "words") (number->string (length (words (arg 0)))))
   ((equal? name "firstword") (let ((lst (words (arg 0)))) (if (null? lst) "" (car lst))))
   ((equal? name "word")
    (let ((lst (words (arg 1))) (n (string->number (string-trim-both (arg 0)))))
      (if (> n (length lst)) "" (list-ref lst (- n 1)))))
   ((equal? name "wordlist")
    (let* ((lst (words (arg 2))) (end (min (length lst) (string->number (string-trim-both (arg 1)))))
           (start (- (string->number (string-trim-both (arg 0))) 1)))
      (if (>= start end) "" (join-items (list-head (list-tail lst start) (- end start)) " "))))
   ((equal? name "abspath")
    (join-items (map absolute-name (words (arg 0))) " "))
   ((equal? name "wildcard")
    (let ((names (arg 0))) (if (truth names) (glob names) "")))
   ((equal? name "eval") (read-text "<eval>" (arg 0)) "")
   ((member name '("info" "warning"))
    (let ((port (if (equal? name "info") (current-output-port) (current-error-port))))
      (display (arg 0) port) (newline port) ""))
   ((equal? name "error") (fail "Ошибка Makefile " (arg 0)))
   ;; Если первое слово не является функцией, всё выражение — имя переменной.
   (else (lookup (ex body) env))))

(define (arguments s)
  (let loop ((i 0) (start 0) (out '()))
    (if (= i (string-length s)) (reverse (cons (substring s start) out))
        (case (string-ref s i)
          ((#\,) (loop (+ i 1) (+ i 1) (cons (substring s start i) out)))
          ((#\() (loop (+ 1 (closing s (+ i 1) #\( #\))) start out))
          (else (loop (+ i 1) start out))))))

(define (reference body env)
  (let ((pair (cut body #\space)))
    (cond
     ((and pair (equal? (car pair) "shell")) (capture-output (expand-text (cdr pair) env) #t))
     ((and pair (not (pos (car pair) #\$)))
      (let* ((name (car pair))
             (limit (cond ((member name '("call" "and" "or")) #f)
                          ((equal? name "intcmp") 5)
                          ((member name '("subst" "patsubst" "wordlist" "if" "foreach" "let")) 3)
                          ((member name '("filter" "filter-out" "findstring" "addprefix" "addsuffix"
                                          "word" "join" "file")) 2)
                          (else 1)))
             (args (arguments (trim (cdr pair)))))
        ;; Запятые после последнего разделителя принадлежат последнему аргументу.
        (function name (if (and limit (> (length args) limit))
                           (append (list-head args (- limit 1))
                                   (list (join-items (list-tail args (- limit 1)) ",")))
                           args) env body)))
     (else
      (let* ((name (expand-text body env)) (split (cut name #\:))
             (subst (and split (cut (cdr split) #\=))))
        (if subst
            (let ((prefix (if (pos (car subst) #\%) "" "%")))
              (substitute (string-append prefix (car subst)) (string-append prefix (cdr subst))
                          (lookup (car split) env)))
            (lookup name env)))))))

;; Ищем парную скобку до вычисления аргументов функции.
(define (closing text i open close)
  (let loop ((n i) (depth 1))
    (when (= n (string-length text)) (fail "Незакрытая ссылка " text))
    (let ((c (string-ref text n)))
      (cond
       ((eq? c open) (loop (+ n 1) (+ depth 1)))
       ((eq? c close) (if (= depth 1) n (loop (+ n 1) (- depth 1))))
       (else (loop (+ n 1) depth))))))

(define (expand-text text env)
  (let loop ((s text) (out '()))
    (let ((i (pos s #\$)))
      (if (not i) (if (null? out) s (apply string-append (reverse (cons s out))))
          (let* ((next (+ i 2)) (prefix (cons (substring s 0 i) out)))
            (when (> next (string-length s)) (fail "Неполная ссылка " s))
            (let ((c (string-ref s (+ i 1))))
              (if (or (eq? c #\() (eq? c #\{))
                  (let ((end (closing s next c (if (eq? c #\() #\) #\}))))
                    (loop (substring s (+ end 1))
                          (cons (reference (substring s next end) env) prefix)))
                  (loop (substring s next)
                        (cons (if (eq? c #\$) "$" (lookup (string c) env)) prefix)))))))))
