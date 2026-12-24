use lighttouch_core::library::Library;
use lighttouch_core::monotonic_ns;
use lighttouch_core::paths::{DataDirs, data_root};
use lighttouch_core::runtime::{BootOptions, Contact, Device, Runtime, State, board_info};
use serde::Serialize;
use std::ffi::{CStr, CString, c_char};
use std::path::Path;
use std::sync::{Mutex, OnceLock};

#[repr(C)]
pub struct LtIosStatus {
    pub state: i32,
    pub engine_ready: bool,
    pub display_sleeping: bool,
    pub storage_failed: bool,
    pub guest_shutdown_confirmed: bool,
    pub dirty: bool,
    pub engine_exit: i32,
    pub frames: u64,
}

#[repr(C)]
pub struct LtIosFrameMeta {
    pub width: u32,
    pub height: u32,
    pub stride: u32,
    pub sequence: u64,
}

static RUNTIME: OnceLock<Mutex<Option<Runtime>>> = OnceLock::new();

fn runtime_lock() -> &'static Mutex<Option<Runtime>> {
    RUNTIME.get_or_init(|| Mutex::new(None))
}

fn dirs() -> DataDirs {
    DataDirs::new(data_root())
}

fn to_c_string(s: &str) -> *mut c_char {
    CString::new(s).unwrap_or_else(|_| CString::new("invalid string").unwrap()).into_raw()
}

fn set_err(err_out: *mut *mut c_char, msg: impl AsRef<str>) {
    if !err_out.is_null() {
        unsafe { *err_out = to_c_string(msg.as_ref()) };
    }
}

fn clear_err(err_out: *mut *mut c_char) {
    if !err_out.is_null() {
        unsafe { *err_out = std::ptr::null_mut() };
    }
}

fn read_c_str(ptr: *const c_char) -> Result<String, String> {
    if ptr.is_null() {
        return Err("null pointer".into());
    }
    Ok(unsafe { CStr::from_ptr(ptr) }.to_string_lossy().into_owned())
}

fn read_opt_c_str(ptr: *const c_char) -> Option<String> {
    if ptr.is_null() {
        None
    } else {
        let s = unsafe { CStr::from_ptr(ptr) }.to_string_lossy().into_owned();
        if s.is_empty() { None } else { Some(s) }
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_free_string(s: *mut c_char) {
    if !s.is_null() {
        unsafe { drop(CString::from_raw(s)) };
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn lt_ios_data_root() -> *mut c_char {
    to_c_string(&data_root().to_string_lossy())
}

#[derive(Serialize)]
struct DeviceEntry {
    id: String,
    name: String,
    board: String,
    build: String,
    selected: bool,
    dirty: bool,
    has_bootrom: bool,
    has_guest_package: bool,
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_list_devices_json(err_out: *mut *mut c_char) -> *mut c_char {
    clear_err(err_out);
    let result = (|| -> Result<String, String> {
        let lib = Library::open(&dirs().library()).map_err(|e| e.to_string())?;
        let records = lib.records().map_err(|e| e.to_string())?;
        let list: Vec<DeviceEntry> = records
            .into_iter()
            .map(|r| DeviceEntry {
                id: r.id,
                name: r.name,
                board: r.board,
                build: r.build,
                selected: r.selected,
                dirty: r.dirty,
                has_bootrom: r.bootrom_path.is_some(),
                has_guest_package: r.guest_package_path.is_some(),
            })
            .collect();
        serde_json::to_string(&list).map_err(|e| e.to_string())
    })();
    match result {
        Ok(json) => to_c_string(&json),
        Err(e) => {
            set_err(err_out, e);
            std::ptr::null_mut()
        }
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_select_device(id: *const c_char, err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    let result = (|| -> Result<(), String> {
        let id = read_c_str(id)?;
        let lib = Library::open(&dirs().library()).map_err(|e| e.to_string())?;
        lib.select(&id).map_err(|e| e.to_string())
    })();
    if let Err(e) = result {
        set_err(err_out, e);
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_rename_device(id: *const c_char, name: *const c_char, err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    let result = (|| -> Result<(), String> {
        let id = read_c_str(id)?;
        let name = read_c_str(name)?;
        let lib = Library::open(&dirs().library()).map_err(|e| e.to_string())?;
        lib.rename(&id, &name).map_err(|e| e.to_string())
    })();
    if let Err(e) = result {
        set_err(err_out, e);
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_delete_device(id: *const c_char, err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    let result = (|| -> Result<(), String> {
        let id = read_c_str(id)?;
        let lib = Library::open(&dirs().library()).map_err(|e| e.to_string())?;
        lib.remove(&id).map_err(|e| e.to_string())
    })();
    if let Err(e) = result {
        set_err(err_out, e);
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_import_device_json(zip_path: *const c_char, err_out: *mut *mut c_char) -> *mut c_char {
    clear_err(err_out);
    let result = (|| -> Result<String, String> {
        let path = read_c_str(zip_path)?;
        let lib = Library::open(&dirs().library()).map_err(|e| e.to_string())?;
        let mut progress = |_phase: &str, _done: u64, _total: u64| true;
        let rec = lib.import_device(Path::new(&path), &mut progress).map_err(|e| e.to_string())?;
        serde_json::to_string(&rec).map_err(|e| e.to_string())
    })();
    match result {
        Ok(json) => to_c_string(&json),
        Err(e) => {
            set_err(err_out, e);
            std::ptr::null_mut()
        }
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_list_states_json(id: *const c_char, err_out: *mut *mut c_char) -> *mut c_char {
    clear_err(err_out);
    let result = (|| -> Result<String, String> {
        let id = read_c_str(id)?;
        let lib = Library::open(&dirs().library()).map_err(|e| e.to_string())?;
        let states = lib.states(&id).map_err(|e| e.to_string())?;
        serde_json::to_string(&states).map_err(|e| e.to_string())
    })();
    match result {
        Ok(json) => to_c_string(&json),
        Err(e) => {
            set_err(err_out, e);
            std::ptr::null_mut()
        }
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_delete_state(id: *const c_char, state_id: *const c_char, err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    let result = (|| -> Result<(), String> {
        let id = read_c_str(id)?;
        let state_id = read_c_str(state_id)?;
        let lib = Library::open(&dirs().library()).map_err(|e| e.to_string())?;
        lib.delete_state(&id, &state_id).map_err(|e| e.to_string())
    })();
    if let Err(e) = result {
        set_err(err_out, e);
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_board_info_json(
    engine_path: *const c_char,
    board: *const c_char,
    err_out: *mut *mut c_char,
) -> *mut c_char {
    clear_err(err_out);
    let result = (|| -> Result<String, String> {
        let engine = read_c_str(engine_path)?;
        let board = read_c_str(board)?;
        let info = board_info(Path::new(&engine), &board).map_err(|e| e.to_string())?;
        serde_json::to_string(&info).map_err(|e| e.to_string())
    })();
    match result {
        Ok(json) => to_c_string(&json),
        Err(e) => {
            set_err(err_out, e);
            std::ptr::null_mut()
        }
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_start_device(
    engine_path: *const c_char,
    record_id: *const c_char,
    load_state: *const c_char,
    recover: bool,
    audio: bool,
    headphones: bool,
    err_out: *mut *mut c_char,
) -> bool {
    clear_err(err_out);
    let result = (|| -> Result<(), String> {
        let mut guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
        if guard.is_some() {
            return Err("Runtime already running in this process".into());
        }
        let engine = read_c_str(engine_path)?;
        let id = read_c_str(record_id)?;
        let load_state = read_opt_c_str(load_state);

        let d = dirs();
        let _ = std::fs::create_dir_all(d.logs());
        let lib = Library::open(&d.library()).map_err(|e| e.to_string())?;
        let rec = lib.record(&id).map_err(|e| e.to_string())?;
        let mut progress = |_done: u64, _total: u64| true;
        let device = Device::open(&lib, &id, recover, &mut progress).map_err(|e| e.to_string())?;

        let opts = BootOptions {
            engine: Path::new(&engine).to_path_buf(),
            bootrom: rec.bootrom_path,
            guest_package: rec.guest_package_path,
            serial_log: Some(d.logs().join(format!("{id}-serial.log"))),
            audio,
            headphones,
            network: None,
            load_state,
        };
        let rt = Runtime::create(device, &opts).map_err(|e| e.to_string())?;
        rt.start().map_err(|e| e.to_string())?;
        *guard = Some(rt);
        Ok(())
    })();
    if let Err(e) = result {
        set_err(err_out, e);
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_poll_status(out: *mut LtIosStatus, err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    if out.is_null() {
        set_err(err_out, "null out pointer");
        return false;
    }
    let result = (|| -> Result<LtIosStatus, String> {
        let guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
        let Some(rt) = guard.as_ref() else {
            return Ok(LtIosStatus {
                state: 0,
                engine_ready: false,
                display_sleeping: false,
                storage_failed: false,
                guest_shutdown_confirmed: false,
                dirty: false,
                engine_exit: 0,
                frames: 0,
            });
        };
        let s = rt.poll().map_err(|e| e.to_string())?;
        let d = rt.diagnose().unwrap_or_default();
        let state_code = match s.state {
            State::Stopped => 0,
            State::Starting => 1,
            State::Running => 2,
            State::Paused => 3,
            State::Stopping => 4,
            State::Failed => 5,
        };
        Ok(LtIosStatus {
            state: state_code,
            engine_ready: d.engine_ready,
            display_sleeping: d.display_sleeping,
            storage_failed: s.storage_failed,
            guest_shutdown_confirmed: s.guest_shutdown_confirmed,
            dirty: s.dirty,
            engine_exit: s.engine_exit,
            frames: s.frames,
        })
    })();
    match result {
        Ok(st) => {
            unsafe { *out = st };
            true
        }
        Err(e) => {
            set_err(err_out, e);
            false
        }
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_pause(paused: bool, err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    let guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
    let Some(rt) = guard.as_ref() else {
        set_err(err_out, "no active runtime");
        return false;
    };
    if let Err(e) = rt.pause(paused) {
        set_err(err_out, e.to_string());
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_request_shutdown(err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    let guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
    let Some(rt) = guard.as_ref() else {
        set_err(err_out, "no active runtime");
        return false;
    };
    if let Err(e) = rt.request_shutdown() {
        set_err(err_out, e.to_string());
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_save_state(name: *const c_char, err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    let result = (|| -> Result<(), String> {
        let name = read_opt_c_str(name);
        let guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
        let rt = guard.as_ref().ok_or("no active runtime")?;
        let mut progress = |_phase: &str, _done: u64, _total: u64| true;
        rt.save_state(name.as_deref(), "Chestnut iOS", &mut progress).map_err(|e| e.to_string())?;
        Ok(())
    })();
    if let Err(e) = result {
        set_err(err_out, e);
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_stop_and_destroy(err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    let mut guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
    let Some(rt) = guard.take() else {
        return true;
    };
    if let Err((rt_back, e)) = rt.destroy() {
        *guard = Some(rt_back);
        set_err(err_out, e.to_string());
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub extern "C" fn lt_ios_set_foreground(foreground: bool) {
    #[cfg(unix)]
    unsafe {
        let name = c"qemu_ios_set_foreground";
        let sym = libc::dlsym(libc::RTLD_DEFAULT, name.as_ptr());
        if !sym.is_null() {
            let f: extern "C" fn(bool) = std::mem::transmute(sym);
            f(foreground);
        }
    }
    #[cfg(not(unix))]
    let _ = foreground;
}

/// Returns 1 if a new frame was copied, 0 if unchanged, -1 on error.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_copy_frame(
    dst: *mut u8,
    capacity: u32,
    since: *mut u64,
    meta: *mut LtIosFrameMeta,
    err_out: *mut *mut c_char,
) -> i32 {
    clear_err(err_out);
    if dst.is_null() || since.is_null() || meta.is_null() {
        set_err(err_out, "null pointer");
        return -1;
    }
    let guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
    let Some(rt) = guard.as_ref() else {
        return 0;
    };
    let slice = unsafe { std::slice::from_raw_parts_mut(dst, capacity as usize) };
    let mut seq = unsafe { *since };
    match rt.copy_frame(slice, &mut seq) {
        Ok(Some(info)) => {
            unsafe {
                *since = seq;
                *meta = LtIosFrameMeta {
                    width: info.width,
                    height: info.height,
                    stride: info.stride,
                    sequence: info.sequence,
                };
            }
            1
        }
        Ok(None) => 0,
        Err(e) => {
            set_err(err_out, e.to_string());
            -1
        }
    }
}

/// Returns number of stereo frames copied (>= 0), or -1 on error.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_pull_pcm(dst: *mut i16, max_samples: u32, err_out: *mut *mut c_char) -> i32 {
    clear_err(err_out);
    if dst.is_null() {
        return 0;
    }
    let guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
    let Some(rt) = guard.as_ref() else {
        return 0;
    };
    let slice = unsafe { std::slice::from_raw_parts_mut(dst, max_samples as usize) };
    match rt.pcm(slice) {
        Ok(frames) => frames as i32,
        Err(e) => {
            set_err(err_out, e.to_string());
            -1
        }
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_send_touch(
    ids: *const u32,
    phases: *const u32,
    xs: *const f64,
    ys: *const f64,
    count: u32,
    err_out: *mut *mut c_char,
) -> bool {
    clear_err(err_out);
    if count == 0 || ids.is_null() || phases.is_null() || xs.is_null() || ys.is_null() {
        return true;
    }
    let n = (count as usize).min(8);
    let (ids, phases, xs, ys) = unsafe {
        (
            std::slice::from_raw_parts(ids, n),
            std::slice::from_raw_parts(phases, n),
            std::slice::from_raw_parts(xs, n),
            std::slice::from_raw_parts(ys, n),
        )
    };
    let contacts: Vec<Contact> = (0..n)
        .map(|i| Contact { id: ids[i], phase: phases[i], x: xs[i], y: ys[i] })
        .collect();
    let guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
    let Some(rt) = guard.as_ref() else {
        return true;
    };
    if let Err(e) = rt.touch(monotonic_ns(), &contacts) {
        set_err(err_out, e.to_string());
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_send_button(button: u32, down: bool, err_out: *mut *mut c_char) -> bool {
    clear_err(err_out);
    let guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
    let Some(rt) = guard.as_ref() else {
        return true;
    };
    if let Err(e) = rt.button(button, down) {
        set_err(err_out, e.to_string());
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_send_motion(
    has_accel: bool,
    ax: f64,
    ay: f64,
    az: f64,
    has_gyro: bool,
    gx: f64,
    gy: f64,
    gz: f64,
    err_out: *mut *mut c_char,
) -> bool {
    clear_err(err_out);
    let guard = runtime_lock().lock().unwrap_or_else(|e| e.into_inner());
    let Some(rt) = guard.as_ref() else {
        return true;
    };
    let accel = has_accel.then_some([ax, ay, az]);
    let gyro = has_gyro.then_some([gx, gy, gz]);
    if let Err(e) = rt.motion(monotonic_ns(), accel, gyro) {
        set_err(err_out, e.to_string());
        return false;
    }
    true
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn lt_ios_poll_vibrator(pulses_out: *mut u64) -> bool {
    #[cfg(unix)]
    unsafe {
        let name = c"qemu_ios_ui_vibrator";
        let sym = libc::dlsym(libc::RTLD_DEFAULT, name.as_ptr());
        if !sym.is_null() {
            let f: extern "C" fn(*mut u64) -> bool = std::mem::transmute(sym);
            return f(pulses_out);
        }
    }
    let _ = pulses_out;
    false
}
