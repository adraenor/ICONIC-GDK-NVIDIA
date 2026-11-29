//! Optional story-mode trainer using ScriptHook VI's version 1 hosted-start ABI.

use anyhow::{Context, Result, bail};
use std::ffi::c_void;
use std::os::windows::ffi::OsStrExt;
use std::path::Path;
use victory_loader::LoadedImage;

#[repr(C)]
struct TitleInfo {
    size: u32,
    version: u32,
    image_base: *mut c_void,
    image_size: u64,
    exe_path: *const u16,
}

const _: () = assert!(size_of::<TitleInfo>() == 32);

#[link(name = "kernel32")]
unsafe extern "system" {
    fn LoadLibraryExW(path: *const u16, file: *mut c_void, flags: u32) -> *mut c_void;
    fn GetProcAddress(module: *mut c_void, name: *const u8) -> *mut c_void;
}

pub(super) fn start(exe: &Path, image: &LoadedImage) -> Result<()> {
    let exe = std::path::absolute(exe)?;
    let package = exe.parent().context("no game directory")?.join("shvi");
    let dll = package.join("shvi_core.dll");
    if !package.join("plugins/trainer.asi").is_file() {
        bail!(
            "trainer.asi missing in {}. Run scripts/Install-ModMenu.ps1 for this game folder.",
            package.display()
        );
    }
    let wide = |p: &Path| p.as_os_str().encode_wide().chain([0]).collect::<Vec<_>>();
    let dll_path = wide(&dll);
    // Restrict dependency resolution to the SDK directory and System32.
    const DLL_DIR_AND_SYSTEM32: u32 = 0x100 | 0x800;
    // SAFETY: absolute, NUL-terminated path to the installed, explicitly enabled SDK.
    let module = unsafe {
        LoadLibraryExW(
            dll_path.as_ptr(),
            std::ptr::null_mut(),
            DLL_DIR_AND_SYSTEM32,
        )
    };
    if module.is_null() {
        return Err(std::io::Error::last_os_error())
            .with_context(|| format!("loading {}", dll.display()));
    }
    // SAFETY: module is kept loaded for the lifetime of its game-thread callbacks.
    let entry = unsafe { GetProcAddress(module, c"victory_on_title_mapped".as_ptr().cast()) };
    if entry.is_null() {
        bail!(
            "{} is missing the ScriptHook VI hosted-start export",
            dll.display()
        );
    }
    let path = wide(&exe);
    let info = TitleInfo {
        size: size_of::<TitleInfo>() as u32,
        version: 1,
        image_base: image.base() as *mut c_void,
        image_size: u64::from(image.info().size_of_image),
        exe_path: path.as_ptr(),
    };
    // SAFETY: the SDK's C export copies the path during this call. The title remains mapped.
    let status = unsafe {
        let start: unsafe extern "C" fn(*const TitleInfo) -> i32 = std::mem::transmute(entry);
        start(&info)
    };
    if status != 0 {
        bail!(
            "ScriptHook VI refused this title ({status}). See {}",
            package.join("shvi.log").display()
        );
    }
    eprintln!("ScriptHook VI started. Press F4 in story mode for the trainer.");
    Ok(())
}
