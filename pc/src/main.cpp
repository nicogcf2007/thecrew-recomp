// The Crew (Xbox 360) en PC, sin emulador.
#include <rex/app/title_app.h>
#include <rex/filesystem/file_system.h>
#include <rex/kernel/title_runtime.h>
#include <rex/path_settings.h>

#include "generated/default/thecrew_init.h"

class ThecrewApp : public rex::app::TitleApp {
 public:
  ThecrewApp() : TitleApp("thecrew", GetRecompiledModule()) {}

 protected:
  // La partida va en cache:/The Crew/1.gameSave y el juego enlaza cache: con /Device/cache0 o cache1.
  // El SDK no monta nada ahi: se pone una carpeta de verdad, la misma para los dos.
  rex::Result<void> OnTitleLaunch(rex::kernel::TitleRuntime& title) override {
    auto carpeta = REX_PATHS().user_root.Get() / "partida" / "cache";
    std::error_code e;
    std::filesystem::create_directories(carpeta, e);
    for (const char* n : {"\\Device\\cache0", "\\Device\\cache1"}) {
      rex::filesystem::MountEntry m;
      m.path = n;
      m.source = carpeta;
      m.flags = rex::filesystem::MountFlags::kWritable;
      REX_TRY_VOID(title.GetFileSystem().Mount(m));
    }
    return TitleApp::OnTitleLaunch(title);
  }
};

REX_TITLE_APP(ThecrewApp)
