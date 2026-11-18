/*
 * Copyright (C) 2026 The LineageOS Project
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#include <android/fdsan.h>
#include <malloc.h>

/*
 * libexynoscamera3 closes fence fds that are owned by a unique_fd, which makes
 * fdsan abort the camera provider. Only warn in the processes that load it.
 *
 * It also drops the top byte of heap pointers before handing them back to
 * free(), which aborts under heap pointer tagging. Disable tagging here.
 */
__attribute__((constructor)) static void shim_fdsan_init(void) {
    android_fdsan_set_error_level(ANDROID_FDSAN_ERROR_LEVEL_WARN_ONCE);
    mallopt(M_BIONIC_SET_HEAP_TAGGING_LEVEL, M_HEAP_TAGGING_LEVEL_NONE);
}
