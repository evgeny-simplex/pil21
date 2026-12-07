// 10jul26 Software Lab. Alexander Burger

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <SDL2/SDL.h>

// Frame Buffer
#define FB_WIDTH  800
#define FB_HEIGHT 600

// PicoLisp Library
int picolisp(char*, int, int, char**);
char *evaluate(char*);
void stoplisp(void);

// Scalable Screen Font
void ssfn(uint32_t *, int, int);

// PicoLisp Frontend
char Expression[4096], *Result;
int X, Y, Down, Move;

char *pil(char *fmt, ...) {
   va_list ap;

   va_start(ap,fmt);
   if (vsnprintf(Expression, sizeof(Expression), fmt, ap) >= sizeof(Expression))
      fprintf(stderr, "Expression too long\n");
   else {
      free(Result);
      Result = evaluate(Expression);
   }
   va_end(ap);
   return Result;
}

// Frame Buffer Update
void drawFB(uint32_t *pixels, SDL_Renderer *ren, SDL_Texture *tex) {
   // Background gradation
   for (int y = 0; y < FB_HEIGHT; ++y) {
      for (int x = 0; x < FB_WIDTH; ++x) {
         uint8_t r = (uint8_t)(x * 255 / FB_WIDTH);
         uint8_t g = (uint8_t)(y * 255 / FB_HEIGHT);
         uint8_t b = 40;
         pixels[y * FB_WIDTH + x] = (255 << 24) | (b << 16) | (g << 8) | r;
      }
   }
   // Draw GUI
   pil("(fbDraw)");
   // Updade View
   SDL_UpdateTexture(tex, NULL, pixels, FB_WIDTH * (int)sizeof(uint32_t));
   SDL_RenderClear(ren);
   SDL_RenderCopy(ren, tex, NULL, NULL);
   SDL_RenderPresent(ren);
}

int main(int ac, char *av[]) {
   SDL_Window *win;
   SDL_Renderer *ren;
   SDL_Texture *tex;
   uint32_t *pixels;
   static char *init[] = {"sdl2gui", "lib.l", "lib/misc.l", "lib/gui.l", "--symbols", "gui", "+"};
   char stack[1024 * 1024];

   if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_EVENTS) != 0)
      fprintf(stderr, "SDL_Init failed: %s\n", SDL_GetError());
   else {
      if (!(win = SDL_CreateWindow("GUI Test", SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED, FB_WIDTH, FB_HEIGHT, SDL_WINDOW_SHOWN | SDL_WINDOW_RESIZABLE)))
         fprintf(stderr, "SDL_CreateWindow failed: %s\n", SDL_GetError());
      else {
         if (!(ren = SDL_CreateRenderer(win, -1, SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC)))
            fprintf(stderr, "SDL_CreateRenderer failed: %s\n", SDL_GetError());
         else {
            if (!(tex = SDL_CreateTexture(ren, SDL_PIXELFORMAT_ABGR8888, SDL_TEXTUREACCESS_STREAMING, FB_WIDTH, FB_HEIGHT)))
               fprintf(stderr, "SDL_CreateTexture failed: %s\n", SDL_GetError());
            else {
               if (pixels = (uint32_t*)malloc((size_t)(FB_WIDTH * FB_HEIGHT * sizeof(uint32_t)))) {
                  if (!picolisp(stack, sizeof(stack), (int)(sizeof(init)/sizeof(char*)), init))
                      fprintf(stderr, "Can't start PicoLisp\n");
                  else {
                     ssfn(pixels, FB_WIDTH, FB_HEIGHT);
                     drawFB(pixels, ren, tex);
                     /*** Command line ***/
                     while (--ac) {
                        printf("-> %s\n", pil(*++av));
                        drawFB(pixels, ren, tex);
                     }
                     /*** Events ***/
                     SDL_StartTextInput();
                     for (;;) {
                        SDL_Event ev;
                        int x, y;

                        while (SDL_PollEvent(&ev)) {
                           switch (ev.type) {
                           case SDL_QUIT:
                              goto quit;
                           case SDL_TEXTINPUT:
                              pil("(fbKey \"%s\")", ev.text.text);
                              break;
                           case SDL_KEYDOWN:
                              switch (ev.key.keysym.sym) {
                                 case SDLK_BACKSPACE:
                                 case SDLK_TAB:
                                 case SDLK_RETURN:
                                 case SDLK_KP_ENTER:
                                 case SDLK_ESCAPE:
                                    pil("(fbKey \"%c\")", ev.key.keysym.sym);
                                    break;
                                 case SDLK_INSERT:
                                    pil("(fbKey \"\e[2~\")");
                                    break;
                                 case SDLK_LEFT:
                                    pil("(fbKey \"\e[D\")");
                                    break;
                                 case SDLK_RIGHT:
                                    pil("(fbKey \"\e[C\")");
                                    break;
                              }
                              break;
                           case SDL_MOUSEBUTTONDOWN:
                              Down = 1,  Move = 0;
                              pil("(fbDn %d %d)", X = ev.button.x, Y = ev.button.y);
                              break;
                           case SDL_MOUSEMOTION:
                              x = ev.motion.x;
                              y = ev.motion.y;
                              if (Move  ||  Down && (x < X-1 || x > X+1 || y < Y-1 || y > Y+1)) {
                                 pil("(fbMove %d %d)", x, y);
                                 Move = 1;
                              }
                              break;
                           case SDL_MOUSEBUTTONUP:
                              if (Down) {
                                 if (!Move)
                                    pil("(fbClick %d %d)", X, Y);
                                 pil("(fbUp %d %d)", X, Y);
                                 Down = Move = 0;
                              }
                              break;
                           }
                           drawFB(pixels, ren, tex);
                        }
                        SDL_Delay(10);
                     }
                  quit:
                     SDL_StopTextInput();
                     ssfn(NULL, 0, 0);
                     stoplisp();
                  }
                  free(pixels);
               }
               SDL_DestroyTexture(tex);
            }
            SDL_DestroyRenderer(ren);
         }
         SDL_DestroyWindow(win);
      }
      SDL_Quit();
   }
   return 0;
}
