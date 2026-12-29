;; Текстовый unified diff для существующих файлов. Пути разбираются как при -p1.
(mes-use-module (srfi srfi-13))

(define (fail reason value)
  (display reason (current-error-port))
  (write value (current-error-port))
  (newline (current-error-port))
  (exit 1))

(define (contents name)
  (unless (file-exists? name) (fail "Нет файла " name))
  (with-input-from-file name (lambda () (read-string))))

(define (path line prefix)
  (unless (string-prefix? prefix line) (fail "Некорректный заголовок " line))
  (let* ((name (car (string-split (substring line 4) #\tab)))
         (parts (string-split name #\/)))
    (when (or (null? (cdr parts)) (member "" parts)
              (member ".." parts) (member "." parts))
      (fail "Недопустимый путь " name))
    (string-join (cdr parts) "/")))

;; Результат — число строк до блока и число строк в блоке.
(define (range token sign)
  (unless (string-prefix? sign token) (fail "Ожидался диапазон " token))
  (let* ((parts (string-split (substring token 1) #\,))
         (start (string->number (car parts)))
         (count (if (null? (cdr parts)) 1 (string->number (cadr parts)))))
    (unless (and (<= (length parts) 2) start count (>= count 0)
                 (>= start (if (zero? count) 0 1)))
      (fail "Некорректный диапазон " token))
    (cons (if (zero? count) start (- start 1)) count)))

(define (hunk header lines)
  (let ((fields (string-split header #\space)))
    (unless (and (>= (length fields) 4) (equal? (list-ref fields 3) "@@"))
      (fail "Некорректный блок " header))
    (let ((from (range (cadr fields) "-")) (to (range (caddr fields) "+")))
      (let loop ((rest lines) (a (cdr from)) (b (cdr to)) (old '()) (new '()))
        (cond
         ((and (zero? a) (zero? b))
          (list (car from) (car to) (cdr from) (cdr to)
                (apply string-append (reverse old))
                (apply string-append (reverse new)) rest))
         ((or (< a 0) (< b 0) (null? rest) (equal? (car rest) ""))
          (fail "Неверное число строк " header))
         (else
          (let ((s (string-append (substring (car rest) 1) "\n")))
            (case (string-ref (car rest) 0)
              ((#\-) (loop (cdr rest) (- a 1) b (cons s old) new))
              ((#\+) (loop (cdr rest) a (- b 1) old (cons s new)))
              ((#\space) (loop (cdr rest) (- a 1) (- b 1) (cons s old) (cons s new)))
              (else (fail "Некорректная строка " (car rest)))))))))))

;; memq ищет конец строки без интерпретации каждого символа в Scheme.
(define (skip-lines chars n file)
  (if (zero? n) chars
      (let ((end (memq #\newline chars)))
        (unless end (fail "Блок за концом файла " file))
        (skip-lines (cdr end) (- n 1) file))))

(define (prefix? chars pattern)
  (or (null? pattern)
      (and (pair? chars) (eq? (car chars) (car pattern))
           (prefix? (cdr chars) (cdr pattern)))))

;; При смещении принимаем только единственное полное совпадение блока.
(define (locate text start old file minimum count)
  (let* ((chars (string->list text))
         (tail (skip-lines chars start file))
         (expected (- (string-length text) (length tail)))
         (pattern (string->list old)))
    (cond
     ((and (>= expected minimum) (prefix? tail pattern)) expected)
     ((< count 2)
      (fail "Не совпала строка в " file))
     (else
      (let search ((rest (list-tail chars minimum)) (found #f))
        (let ((end (memq #\newline rest)))
          (cond
           ((not end) (or found (fail "Не найден контекст в " file)))
           ((prefix? rest pattern)
            (when found (fail "Неоднозначный контекст в " file))
            (search (cdr end) (- (string-length text) (length rest))))
           (else (search (cdr end) found)))))))))

(define (apply-file file lines)
  (let loop ((text (contents file)) (rest lines) (delta 0) (last 0) (minimum 0))
    (if (and (pair? rest) (string-prefix? "@@ " (car rest)))
        (let* ((block (hunk (car rest) (cdr rest)))
               (start (+ delta (car block)))
               (old (list-ref block 4)) (new (list-ref block 5)))
          (unless (and (= start (cadr block)) (>= start last))
            (fail "Несогласованные диапазоны " (car rest)))
          (let ((pos (locate text start old file minimum (caddr block))))
            (loop (string-append (substring text 0 pos) new
                                 (substring text (+ pos (string-length old))))
                  (list-ref block 6) (+ delta (- (list-ref block 3) (caddr block)))
                  (+ start (list-ref block 3)) (+ pos (string-length new)))))
        (cons text rest))))

(define (save result)
  (with-output-to-file (car result) (lambda () (display (cdr result)))))

;; Проверяем все файлы патча до первой записи.
(define (patch name)
  (let loop ((lines (string-split (contents name) #\newline)) (files '()))
    (cond
     ((or (null? lines) (and (pair? files) (equal? (car lines) "-- ")))
      (when (null? files) (fail "Нет блоков в " name))
      (for-each save files))
     ((string-prefix? "--- " (car lines))
      (let ((file (path (car lines) "--- ")))
        (when (assoc file files) (fail "Повторный файл " file))
        (unless (and (pair? (cdr lines)) (equal? file (path (cadr lines) "+++ "))
                     (pair? (cddr lines)) (string-prefix? "@@ " (caddr lines)))
          (fail "Ожидался блок для " file))
        (let ((result (apply-file file (cddr lines))))
          (loop (cdr result) (cons (cons file (car result)) files)))))
     ((or (null? files) (equal? (car lines) "")
          (string-prefix? "diff " (car lines)) (string-prefix? "index " (car lines)))
      (loop (cdr lines) files))
     (else (fail "Лишняя строка " (car lines))))))

(when (null? (cdr (command-line))) (fail "Укажите файл патча " (car (command-line))))
(for-each patch (cdr (command-line)))
