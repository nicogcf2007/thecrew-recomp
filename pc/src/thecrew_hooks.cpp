// Hooks propios. mando virtual y contador de cuadros para las pruebas (herramientas/teclas.py)
#include "generated/default/thecrew_funcs.h"

#include <rex/ppc/hook.h>

#define WIN32_LEAN_AND_MEAN
#include <windows.h>

namespace {
// Memoria compartida Local\thecrew_mando: la escribe la prueba y aqui solo se lee, salvo cuadros
struct Mando {
  volatile u32 activo;
  volatile u16 botones;
  volatile u8 lt, rt;
  volatile i16 lx, ly, rx, ry;
  volatile u32 cuadros;
};
Mando* AbreMando() {
  static Mando* m = [] {
    HANDLE h = CreateFileMappingA(INVALID_HANDLE_VALUE, nullptr, PAGE_READWRITE, 0, sizeof(Mando),
                                  "Local\\thecrew_mando");
    return h ? static_cast<Mando*>(MapViewOfFile(h, FILE_MAP_ALL_ACCESS, 0, 0, sizeof(Mando))) : nullptr;
  }();
  return m;
}
}  // namespace

// XInputGetState(usuario, estado): si la prueba esta activa, manda su mando
REX_DETOUR(sub_838B6730, u32, (u32 usuario, u8* estado)) {
  u32 r = original(usuario, estado);
  Mando* m = AbreMando();
  if (!m || !m->activo || usuario != 0 || !estado) return r;
  static u32 paquete = 0;
  auto w16 = [&](int o, u16 v) { estado[o] = u8(v >> 8); estado[o + 1] = u8(v); };
  ++paquete;
  w16(0, u16(paquete >> 16));
  w16(2, u16(paquete));
  w16(4, m->botones);
  estado[6] = m->lt;
  estado[7] = m->rt;
  w16(8, u16(m->lx));
  w16(10, u16(m->ly));
  w16(12, u16(m->rx));
  w16(14, u16(m->ry));
  return 0;
}

// Presentacion de cada cuadro
REX_DETOUR(sub_83164230, void, (PPCContext& ctx)) {
  if (Mando* m = AbreMando()) m->cuadros = m->cuadros + 1;
  original(ctx);
}
