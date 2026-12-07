// 16jul26 Software Lab. Alexander Burger
// https://wiki.osdev.org/Scalable_Screen_Font
// https://gitlab.com/bztsrc/scalable-font2/blob/master/docs/API.md

#include <stdint.h>
#include <stdlib.h>

uint32_t *Pixmap;
int PixDX, PixDY, OrgX, OrgY;

void org(int x, int y) {
   OrgX = x,  OrgY = y;
}

/* Scalable Screen Font (Normal renderer) */

#define SSFN_IMPLEMENTATION
#include "../fb/ssfn.h"

static ssfn_buf_t *Buf;
static ssfn_t *Ctx;

void ssfn(uint32_t *pm, int width, int height) {
   if (pm) {
      Buf = malloc(sizeof(ssfn_buf_t));
      Buf->ptr = (uint8_t*)(Pixmap = pm);
      Buf->w = PixDX = width;
      Buf->h = PixDY = height;
      Buf->p = width * 4;
      Buf->x = 0;
      Buf->y = 0;
      Buf->fg = 0xFFAAAAAA;
      Buf->bg = 0;
      Ctx = malloc(sizeof(ssfn_t));
      memset(Ctx, 0, sizeof(ssfn_t));
      OrgX = OrgY = 0;
   }
   else {
      ssfn_free(Ctx),  Ctx = NULL;
      free(Buf),  Buf = NULL;
   }
}

const char *ssfnLoad(ssfn_font_t *font) {
   int e;

   if ((e = ssfn_load(Ctx, font)) != SSFN_OK)
      return ssfn_error(e);
   return NULL;
}

const char *ssfnFont(int size, char *fmt) {
   int family = 0, style = 0, e;

   while (*fmt) {
      switch (*fmt++) {
      case 'S':
         family = SSFN_FAMILY_SANS;
         break;
      case 'M':
         family = SSFN_FAMILY_MONOSPACE;
         break;
      case 'B':
         style |= SSFN_STYLE_BOLD;
         break;
      case 'I':
         style |= SSFN_STYLE_ITALIC;
         break;
      case 'U':
         style |= SSFN_STYLE_UNDERLINE;
         break;
      defaul:
         return "Bad font format";
      }
   }
   if ((e = ssfn_select(Ctx, family, NULL, style, size)) != SSFN_OK)
      return ssfn_error(e);
   return NULL;
}

void ssfnColor(uint32_t fg, uint32_t bg) {
   Buf->fg = fg;
   Buf->bg = bg;
}

const char *ssfnRender(int x, int y, char *p) {
   int n;

   Buf->x = OrgX + x;
   Buf->y = OrgY + y;
   while ((n = ssfn_render(Ctx, Buf, p)) > 0)
      p += n;
   return n == SSFN_OK? NULL : ssfn_error(n);
}

const char *ssfnMeasure(char *str, int *w, int *h, int *left, int *top) {
   int e;

   if ((e = ssfn_bbox(Ctx, str, w, h, left, top)) != SSFN_OK)
      return ssfn_error(e);
   return NULL;
}

/* Drawing */

static void pixel(uint32_t *p, int a, uint32_t col) {
   int b = 255 - a;
   int c = *p;

   if (a == 255)
      *p = col;
   else {
      *p =
         (col & 255) * a + (c & 255) * b >> 8  |
         (col >> 8 & 255) * a + (c >> 8 & 255) * b >> 8  <<  8  |
         (col >> 16 & 255) * a + (c >> 16 & 255) * b >> 8  <<  16  |
         0xFF000000;
   }
}

void dot(int x, int y, uint32_t col) {
   if ((x += OrgX) >= 0  &&  (y += OrgY) >= 0  &&  x < PixDX  &&  y < PixDY)
      pixel(Pixmap + x + y * PixDX, col >> 24, col);
}

static void fillRect(int x, int y, int dx, int dy, uint32_t col) {
   uint32_t *p = Pixmap + x + y * PixDX;
   int c = dx;
   int d = PixDX - dx + 1;

   for (;;) {
      pixel(p, col >> 24, col);
      if (--dx > 0)
         ++p;
      else {
         if (--dy <= 0)
            break;
         p += d;
         dx = c;
      }
   }
}

static void fillQuadrant(int x, int y, int r, int q, uint32_t col) {
   int ri2 = (r - 1) * (r - 1);
   int ro2 = r * r;
   uint32_t *p;
   int dy = r;

   do {
      int dx = r;

      do {
         int di2 = dx * dx + dy * dy;
         int px = x;
         int py = y;

         switch (q) {
         case 1:
            px -= dx,  py -= dy;
            break;
         case 2:
            px += dx,  py -= dy;
            break;
         case 3:
            px += dx,  py += dy;
            break;
         case 4:
            px -= dx,  py += dy;
            break;
         }
         p = Pixmap + px + py * PixDX;
         if (ri2 > di2)
            pixel(p, col >> 24, col);
         else if (ro2 > di2) {
            int a = col >> 24;
            int d = 255 * (ro2 - di2) / (ro2 - ri2);

            pixel(p, a == 255? d : d * a >> 8, col);
         }
      } while (--dx >= 0);
   } while (--dy >= 0);
}

void rect(int x, int y, int dx, int dy, int r, uint32_t col) {
   if ((x += OrgX) < 0)
      x = 0;
   else if (x >= PixDX)
      return;
   if ((y += OrgY) < 0)
      y = 0;
   else if (y >= PixDY)
      return;
   if (x + dx >= PixDX) {
      if ((dx = PixDX - x) / 2 < r)
         r = dx / 2 - 1;
   }
   else if (x + dx < 0)
      return;
   if (y + dy >= PixDY) {
      if ((dy = PixDY - y) / 2 < r)
         r = dy / 2 - 1;
   }
   else if (y + dy < 0)
      return;
   if (r == 0)
      fillRect(x, y, dx, dy, col);
   else {
      fillRect(x + r, y, dx - r - r, dy, col);
      fillRect(x, y + r, r, dy - r - r, col);
      fillRect(x + dx - r, y + r, r, dy - r - r, col);
      fillQuadrant(x + r - 1, y + r - 1, r, 1, col);
      fillQuadrant(x + dx - r, y + r - 1, r, 2, col);
      fillQuadrant(x + dx - r, y + dy - r, r, 3, col);
      fillQuadrant(x + r - 1, y + dy - r, r, 4, col);
   }
}

void clear(int x, int y, int dx, int dy) {
   uint32_t col = Buf->bg;

   if ((x += OrgX) < 0)
      x = 0;
   else if (x >= PixDX)
      return;
   if ((y += OrgY) < 0)
      y = 0;
   else if (y >= PixDY)
      return;
   if (x + dx >= PixDX)
      dx = PixDX - x;
   else if (x + dx < 0)
      return;
   if (y + dy >= PixDY)
      dy = PixDY - y;
   else if (y + dy < 0)
      return;
   while (--dy >= 0) {
      uint32_t *p = Pixmap + y++ * PixDX + x;

      for (int n = dx; --n >= 0;)
         *p++ = col;
   }
}
