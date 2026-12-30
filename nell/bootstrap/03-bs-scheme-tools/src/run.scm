;; system* в Mes ждёт любого потомка. При активных рецептах ждать
;; именно процесс запущенной синхронной команды.
(define invoke system*)
(define cleanup #f)
(define (run program . args)
  (let ((status (apply invoke program args)))
    (unless (zero? status)
      (write (cons program args) (current-error-port))
      (newline (current-error-port))
      (when cleanup (cleanup))
      (exit 1))))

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
