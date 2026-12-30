;; Текстовый unified diff для существующих файлов. Пути разбираются как при -p1.
(mes-use-module (srfi srfi-13))
(load "/tools/run.scm")

(define (fail reason value)
  (display reason (current-error-port))
  (write value (current-error-port))
  (newline (current-error-port))
  (exit 1))

(define (contents name)
  (unless (file-exists? name) (fail "Нет файла " name))
  (read-contents name))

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
(define (skip-lines chars n)
  (if (zero? n) chars
      (let ((end (memq #\newline chars)))
        (and end (skip-lines (cdr end) (- n 1))))))

(define (prefix? chars pattern)
  (or (null? pattern)
      (and (pair? chars) (eq? (car chars) (car pattern))
           (prefix? (cdr chars) (cdr pattern)))))

;; Возвращаем позицию в тексте и число строк перед найденным блоком.
;; Искать можно только в ещё не обработанной части файла.
(define (locate text start old file minimum line)
  (let* ((chars (list-tail (string->list text) minimum))
         (tail (and (>= start line) (skip-lines chars (- start line))))
         (pattern (string->list old)))
    (define (position rest n)
      (cons (- (string-length text) (length rest)) n))
    (cond
     ((and tail (prefix? tail pattern)) (position tail start))
     ((null? pattern) (fail "Вставка за границами блока в " file))
     (else
      (let search ((rest chars) (n line) (found #f))
        (if (null? rest) (or found (fail "Не найден контекст в " file))
            (let ((end (memq #\newline rest))
                  (match (prefix? rest pattern)))
              (when (and match found) (fail "Неоднозначный контекст в " file))
              (search (if end (cdr end) '()) (+ n 1)
                      (if match (position rest n) found)))))))))

(define (apply-file file lines)
  (let loop ((text (contents file)) (rest lines) (delta 0) (offset 0) (last 0) (minimum 0))
    (if (and (pair? rest) (string-prefix? "@@ " (car rest)))
        (let* ((block (hunk (car rest) (cdr rest)))
               (start (+ delta (car block)))
               (old (list-ref block 4)) (new (list-ref block 5)))
          (unless (and (= start (cadr block)) (>= start last))
            (fail "Несогласованные диапазоны " (car rest)))
          ;; Заголовки проверяются без сдвига, поиск учитывает фактическую строку.
          (let* ((hit (locate text (+ start offset) old file minimum (+ last offset)))
                 (pos (car hit)))
            (loop (string-append (substring text 0 pos) new
                                 (substring text (+ pos (string-length old))))
                  (list-ref block 6) (+ delta (- (list-ref block 3) (caddr block)))
                  (- (cdr hit) start) (+ start (list-ref block 3)) (+ pos (string-length new)))))
        (cons text rest))))

(define (save result)
  (write-contents (car result) (lambda () (display (cdr result)))))

;; Не пропускать операции Git как произвольную преамбулу перед текстом.
(define (metadata? line)
  (or (string-prefix? "old mode " line) (string-prefix? "new mode " line)
      (string-prefix? "new file mode " line) (string-prefix? "deleted file mode " line)
      (string-prefix? "copy from " line) (string-prefix? "copy to " line)
      (string-prefix? "rename from " line) (string-prefix? "rename to " line)
      (string-prefix? "GIT binary patch" line)))

;; Проверяем все файлы патча до первой записи.
(define (patch name)
  (let loop ((lines (string-split (contents name) #\newline)) (files '()))
    (cond
     ((or (null? lines) (and (pair? files) (equal? (car lines) "-- ")))
      (when (null? files) (fail "Нет блоков в " name))
      (for-each save files))
     ((metadata? (car lines)) (fail "Неподдерживаемая операция Git " (car lines)))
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
