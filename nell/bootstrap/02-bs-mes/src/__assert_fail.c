/* -*-comment-start: "//";comment-end:""-*-
 * GNU Mes --- Maxwell Equations of Software
 * Copyright © 2016,2017,2018,2019,2022 Jan (janneke) Nieuwenhuizen <janneke@gnu.org>
 *
 * This file is part of GNU Mes.
 *
 * GNU Mes is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 3 of the License, or (at
 * your option) any later version.
 *
 * GNU Mes is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with GNU Mes.  If not, see <http://www.gnu.org/licenses/>.
 */

#include <mes/lib.h>
#include <assert.h>
#include <stdlib.h>

/* M2-Planet вычисляет оба операнда &&. У assert_msg нет имени файла
   и функции, поэтому проверяем указатель до чтения строки. */
static void
assert_context (char const *text)
{
  if (text)
    if (*text)
      {
        eputs (text);
        eputs (":");
      }
}

void
__assert_fail (char const *msg, char const *file, unsigned line,
               char const *function)
{
  assert_context (file);
  if (line)
    {
      eputs (itoa (line));
      eputs (":");
    }
  assert_context (function);
  eputs ("assert fail: ");
  eputs (msg);
  eputs ("\n");
  exit (1);
}
