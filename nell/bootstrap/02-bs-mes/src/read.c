/* Ранний Mes на M2-Planet. Каждый открытый файл имеет свой буфер,
   поскольку загрузка модуля может прерывать чтение другого модуля. */
#include <mes/lib.h>
#include <stdlib.h>
#include <string.h>

#define READ_BLOCK 4096

struct input_buffer
{
  char *data;
  size_t pos;
  size_t end;
};

struct input_buffer *inputs;

size_t
__buffered_read_clear (int fd)
{
  if (!inputs || fd < 3 || fd >= __FILEDES_MAX) return 0;
  size_t unread = inputs[fd].end - inputs[fd].pos;
  inputs[fd].pos = 0;
  inputs[fd].end = 0;
  return unread;
}

ssize_t
read (int fd, void *buffer, size_t size)
{
  if (!size) return 0;
  if (fd < 3 || fd >= __FILEDES_MAX)
    return _read (fd, buffer, size);

  if (!inputs)
    {
      size_t bytes = sizeof (struct input_buffer) * __FILEDES_MAX;
      inputs = malloc (bytes);
      if (!inputs) return _read (fd, buffer, size);
      memset (inputs, 0, bytes);
    }

  char *data = inputs[fd].data;
  if (inputs[fd].pos == inputs[fd].end)
    {
      if (size >= READ_BLOCK) return _read (fd, buffer, size);
      if (!data)
        {
          data = malloc (READ_BLOCK);
          if (!data) return _read (fd, buffer, size);
          inputs[fd].data = data;
        }
      ssize_t count = _read (fd, data, READ_BLOCK);
      if (count <= 0) return count;
      inputs[fd].pos = 0;
      inputs[fd].end = count;
    }

  size_t available = inputs[fd].end - inputs[fd].pos;
  if (size > available) size = available;
  memcpy (buffer, data + inputs[fd].pos, size);
  inputs[fd].pos = inputs[fd].pos + size;
  return size;
}
