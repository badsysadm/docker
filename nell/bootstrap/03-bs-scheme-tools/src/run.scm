;; system* в Mes ждёт любого потомка. При активных рецептах ждать
;; именно процесс запущенной синхронной команды.
(define invoke system*)
(define cleanup #f)
;; Mes возвращает необработанный статус waitpid, в том числе при system*.
(define (status-message status)
  (let ((signal (logand status 127)))
    (if (zero? signal)
        (string-append "код выхода " (number->string (quotient status 256)))
        (string-append "сигнал " (number->string signal)))))

(define (run-command goal argv)
  (let ((status (apply invoke argv)))
    (unless (zero? status)
      (when goal
        (display "Цель " (current-error-port))
        (write goal (current-error-port))
        (display ", " (current-error-port)))
      (display (status-message status) (current-error-port))
      (display ", команда " (current-error-port))
      (write argv (current-error-port))
      (newline (current-error-port))
      (when cleanup (cleanup))
      (exit (if (zero? (logand status 127)) (quotient status 256) 1)))))

(define (run program . args)
  (run-command #f (cons program args)))

;; Ранний Mes восстанавливает текущий порт, но оставляет файл открытым.
(define (with-file path open-port redirect thunk)
  (let* ((port (open-port path))
         (result (redirect port thunk)))
    (core:close-file-port port)
    result))

(define (read-contents path)
  (with-file path open-input-file with-input-from-port (lambda () (read-string))))

(define (write-contents path thunk)
  (with-file path open-output-file with-output-to-port thunk))
