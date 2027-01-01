/* Linux x86_64. В ранней Mes libc нет этих обёрток. */
#define PATCH_FCHOWN 93
#define PATCH_FCHMOD 91
#define PATCH_LCHOWN 94
#define PATCH_SIGPENDING 127
#define PATCH_EINTR 4
#define PATCH_EXDEV 18
#define PATCH_EIO 5
#define PATCH_EPERM 1

long
patch_write_all (long fd, struct scm *text)
{
  long data = cast_charp_to_long (cell_bytes (text->string));
  long left = text->length;
  while (left > 0)
    {
      long n = __sys_call3 (SYS_write, fd, data, left);
      if (n != -PATCH_EINTR)
        {
          if (n < 0) return n;
          if (n == 0) return -PATCH_EIO;
          data = data + n;
          left = left - n;
        }
    }
  return 0;
}

/* В stat ядра mode и uid занимают по 32 бита, gid идёт за uid.
   M2-Planet на amd64 отводит целое машинное слово под int. */
long
patch_attributes (long fd, long path, long *info, long mode, long stamp, long backup)
{
  long result = 0;
  if (info != 0)
    {
      long uid = info[3] >> 32;
      long gid = info[4] & 0xffffffff;
      long op = PATCH_FCHOWN;
      long object = fd;
      if (fd < 0)
        {
          op = PATCH_LCHOWN;
          object = path;
        }
      result = __sys_call3 (op, object, uid, gid);
      if (result == -PATCH_EPERM)
        result = __sys_call3 (op, object, -1, gid);
      if (result < 0 && result != -PATCH_EPERM) return result;
      if (mode < 0) mode = info[3] & 4095;
    }
  if (fd >= 0 && mode >= 0)
    {
      if (!backup) mode = mode & 511;
      result = __sys_call2 (PATCH_FCHMOD, fd, mode);
      if (result < 0) return result;
    }
  if (stamp >= 0 || (backup && info != 0))
    {
      long *times = cast_voidp_to_longp (malloc (32));
      if (backup)
        {
          times[0] = info[9];
          times[1] = info[10];
          times[2] = info[11];
          times[3] = info[12];
        }
      else
        {
          times[0] = stamp;
          times[1] = 0;
          times[2] = stamp;
          times[3] = 0;
        }
      return __sys_call4 (SYS_utimensat, AT_FDCWD, path, cast_voidp_to_long (times), 256);
    }
  return 0;
}

struct scm *
patch_unlink (struct scm *name)
{
  long path = cast_charp_to_long (cell_bytes (name->string));
  return make_number (__sys_call1 (SYS_unlink, path));
}

struct scm *
patch_mtime (struct scm *name)
{
  long path = cast_charp_to_long (cell_bytes (name->string));
  long *info = cast_voidp_to_longp (malloc (144));
  if (__sys_call2 (SYS_lstat, path, cast_voidp_to_long (info)) < 0) return cell_f;
  return make_number (info[11]);
}

/* Список параметров: временное имя, исходник, режим, время, признак копии.
   Проверки и запись выполняются до замены имени. При ошибке удаляем
   только временный файл, созданный этим вызовом. */
struct scm *
patch_output (struct scm *name, struct scm *text, struct scm *args)
{
  if (name == cell_f) return make_number (patch_write_all (1, text));
  long dest = cast_charp_to_long (cell_bytes (name->string));
  long tmp = cast_charp_to_long (cell_bytes (args->car->string));
  args = args->cdr;
  long source = 0;
  long *info = 0;
  if (args->car != cell_f)
    {
      source = cast_charp_to_long (cell_bytes (args->car->string));
      info = cast_voidp_to_longp (malloc (144));
      long status = __sys_call2 (SYS_lstat, source, cast_voidp_to_long (info));
      if (status < 0) return make_number (status);
    }
  args = args->cdr;
  long mode = args->car->value;
  args = args->cdr;
  long stamp = args->car->value;
  args = args->cdr;
  long backup = args->car->value;
  /* SIGHUP, SIGINT, SIGQUIT, SIGPIPE, SIGTERM и SIGXFSZ. Отложенный сигнал
     доставляется после удаления временного имени или rename. */
  long *mask = cast_voidp_to_longp (malloc (24));
  long addr = cast_voidp_to_long (mask);
  mask[0] = 0x1005007;
  long result = __sys_call4 (SYS_rt_sigprocmask, 0, addr, addr + 8, 8);
  if (result < 0) return make_number (result);
  long created = 0;
  long linked = 0;
  long fd = -1;
  if (backup && source != 0)
    {
      /* Если предыдущая копия уже является ссылкой на тот же inode,
         rename двух имён ничего не удалит. */
      long *old = cast_voidp_to_longp (malloc (144));
      if (__sys_call2 (SYS_lstat, dest, cast_voidp_to_long (old)) == 0)
        {
          if (info[0] == old[0] && info[1] == old[1])
            {
              result = __sys_call4 (SYS_rt_sigprocmask, 2, addr + 8, 0, 8);
              return make_number (result);
            }
        }
      result = __sys_call2 (SYS_link, source, tmp);
      if (result == 0)
        {
          created = 1;
          linked = 1;
        }
      else if (result == -PATCH_EXDEV || result == -PATCH_EPERM) result = 0;
    }
  if (!linked && result == 0)
    {
      if ((mode & 61440) == 40960)
        result = __sys_call2 (SYS_symlink, cast_charp_to_long (cell_bytes (text->string)), tmp);
      else
        {
          long flags = O_WRONLY | O_CREAT | O_EXCL;
          long perms = 438;
          if (info != 0 || mode >= 0) perms = 384;
          fd = __sys_call3 (SYS_open, tmp, flags, perms);
          if (fd < 0) result = fd;
        }
      if (result == 0)
        {
          created = 1;
          if (fd >= 0) result = patch_write_all (fd, text);
          if (result == 0) result = patch_attributes (fd, tmp, info, mode, stamp, backup);
          if (fd >= 0)
            {
              if (result == 0) result = __sys_call1 (SYS_fsync, fd);
              long closed = __sys_call1 (SYS_close, fd);
              if (result == 0) result = closed;
            }
        }
    }
  if (result == 0)
    {
      result = __sys_call2 (PATCH_SIGPENDING, addr + 16, 8);
      if (result == 0)
        {
          if ((mask[2] & mask[0] & ~mask[1]) != 0) result = -PATCH_EINTR;
        }
      if (result == 0) result = __sys_call2 (SYS_rename, tmp, dest);
    }
  if (created && result < 0) __sys_call1 (SYS_unlink, tmp);
  long restored = __sys_call4 (SYS_rt_sigprocmask, 2, addr + 8, 0, 8);
  if (result == 0) result = restored;
  return make_number (result);
}
