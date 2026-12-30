(define (show key)
  (core:display key)
  (core:display "=")
  (core:display (getenv key))
  (core:display "\n"))

;; Проверяем исходное окружение до добавления собственных переменных.
(show "LC_ALL")
(unsetenv "LC_ALL")
(show "LC_ALL")

(setenv "NELL" "one")
(setenv "NELL_MORE" "two")
(setenv "NELL_LAST" "")
(unsetenv "NELL")
(unsetenv "NELL")
(show "NELL")
(show "NELL_MORE")
(unsetenv "NELL_LAST")
(show "NELL_LAST")

;; Повторное добавление и отклонение недопустимых имён.
(setenv "NELL" "new")
(core:display (unsetenv "NELL=new"))
(core:display (unsetenv ""))
(core:display "\n")
(show "NELL")
