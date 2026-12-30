/* M2-Planet пропускает mescc-builtins.c и mescc-posix.c.
   Добавляем закрытие файлов к встроенным процедурам раннего Mes. */
struct scm *
close_file_port (struct scm *port)
{
  if (port->type != TNUMBER || port->value < 3)
    error (cell_symbol_wrong_type_arg, cons (make_string0 ("close-file-port"), port));
  if (close (port->value) != 0)
    error (cell_symbol_system_error, cons (make_string0 ("Error closing port"), port));
  return cell_unspecified;
}

struct scm *
bootstrap_builtins (struct scm *env)
{
  struct scm *builtins = mes_builtins (env);
  unsigned short index = length__ (builtins) - length__ (env);
  builtins = init_builtin (&index, "core:patch-output", 3, &patch_output, builtins);
  builtins = init_builtin (&index, "core:patch-unlink", 1, &patch_unlink, builtins);
  builtins = init_builtin (&index, "core:patch-mtime", 1, &patch_mtime, builtins);
  return init_builtin (&index, "core:close-file-port", 1, &close_file_port, builtins);
}

/* Следующий за этим файлом src/mes.c вызывает расширенную регистрацию. */
#define mes_builtins bootstrap_builtins
