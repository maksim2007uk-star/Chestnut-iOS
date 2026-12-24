#ifndef LIGHTTOUCH_IOS_H
#define LIGHTTOUCH_IOS_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    int32_t state; /* 0=stopped, 1=starting, 2=running, 3=paused, 4=stopping, 5=failed */
    bool engine_ready;
    bool display_sleeping;
    bool storage_failed;
    bool guest_shutdown_confirmed;
    bool dirty;
    int32_t engine_exit;
    uint64_t frames;
} LtIosStatus;

typedef struct {
    uint32_t width;
    uint32_t height;
    uint32_t stride;
    uint64_t sequence;
} LtIosFrameMeta;

void lt_ios_free_string(char *s);
char *lt_ios_data_root(void);

/* Devices & PC ZIP64 import (returns JSON string or NULL; error in *err_out) */
char *lt_ios_list_devices_json(char **err_out);
bool lt_ios_select_device(const char *id, char **err_out);
bool lt_ios_rename_device(const char *id, const char *name, char **err_out);
bool lt_ios_delete_device(const char *id, char **err_out);
char *lt_ios_import_device_json(const char *zip_path, char **err_out);
char *lt_ios_list_states_json(const char *id, char **err_out);
bool lt_ios_delete_state(const char *id, const char *state_id, char **err_out);
char *lt_ios_board_info_json(const char *engine_path, const char *board, char **err_out);

/* Runtime lifecycle */
bool lt_ios_start_device(const char *engine_path, const char *record_id, const char *load_state,
                         bool recover, bool audio, bool headphones, char **err_out);
bool lt_ios_poll_status(LtIosStatus *out, char **err_out);
bool lt_ios_pause(bool paused, char **err_out);
bool lt_ios_request_shutdown(char **err_out);
bool lt_ios_save_state(const char *name, char **err_out);
bool lt_ios_stop_and_destroy(char **err_out);
void lt_ios_set_foreground(bool foreground);

/* Video, Audio, Touch, Buttons, Gyro/Accelerometer */
int32_t lt_ios_copy_frame(uint8_t *dst, uint32_t capacity, uint64_t *since, LtIosFrameMeta *meta, char **err_out);
int32_t lt_ios_pull_pcm(int16_t *dst, uint32_t max_samples, char **err_out);
bool lt_ios_send_touch(const uint32_t *ids, const uint32_t *phases, const double *xs, const double *ys, uint32_t count, char **err_out);
bool lt_ios_send_button(uint32_t button, bool down, char **err_out);
bool lt_ios_send_motion(bool has_accel, double ax, double ay, double az,
                        bool has_gyro, double gx, double gy, double gz, char **err_out);
bool lt_ios_poll_vibrator(uint64_t *pulses_out);

#ifdef __cplusplus
}
#endif

#endif
