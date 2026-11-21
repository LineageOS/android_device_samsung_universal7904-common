#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from pathlib import Path

from extract_utils.elf_parser import ELFFile
from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixup_vendorcompat,
    lib_fixups_user_type,
    libs_proto_3_9_1,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'device/samsung/universal7904-common',
    'hardware/samsung',
    'hardware/samsung_slsi-linaro/exynos',
    'hardware/samsung_slsi-linaro/graphics',
]

lib_fixups: lib_fixups_user_type = {
    libs_proto_3_9_1: lib_fixup_vendorcompat,
}

def fixup_gpsd(ctx, file, file_path, *, tmp_dir):
    # gpsd searches backwards from EOF for its embedded Kepler firmware.
    patched_elf = Path(tmp_dir, 'gpsd')
    with open(file_path, 'rb') as gpsd:
        elf = ELFFile(gpsd)
        ehdr = elf.ehdr
        elf_end = max(
            ehdr.e_ehsize,
            ehdr.e_phoff + ehdr.e_phnum * ehdr.e_phentsize,
            ehdr.e_shoff + ehdr.e_shnum * ehdr.e_shentsize,
            *(phdr.p_offset + phdr.p_filesz for phdr in elf.iter_segments()),
            *(
                shdr.sh_offset + shdr.sh_size
                for shdr in elf.iter_sections()
                if shdr.sh_type != 8  # SHT_NOBITS
            ),
        )
        patched_elf.write_bytes(gpsd.read(elf_end))
        overlay = gpsd.read()

    if not overlay[-32:].startswith((b'2148-', b'4148-')):
        raise ValueError('gpsd is missing its Kepler firmware trailer')

    fixup = (
        blob_fixup()
        .replace_needed('libssl.so', 'libssl-v33.so')
        .replace_needed('libcrypto.so', 'libcrypto-v33.so')
    )
    fixup.run(ctx, file, str(patched_elf))
    Path(file_path).write_bytes(patched_elf.read_bytes() + overlay)


blob_fixups: blob_fixups_user_type = {
    'vendor/bin/hw/gpsd': blob_fixup().call(fixup_gpsd),
    (
        'vendor/bin/hw/rild',
        'vendor/lib64/libsec-ril-dsds.so',
        'vendor/lib64/libsec-ril.so',
    ): blob_fixup()
        .replace_needed('libril.so', 'libril-samsung.so'),
    'vendor/lib/hw/audio.primary.exynos7904.so': blob_fixup()
        .replace_needed('libaudioroute.so', 'libaudioroute.universal7904.so')
        .replace_needed('libtinyalsa.so', 'libtinyalsa.universal7904.so')
        .add_needed('libshim_audioparams.so')
        .binary_regex_replace(b'str_parms_get_str', b'str_parms_get_mod'),
    (
        'vendor/lib/lib_SamsungRec_07010.so',
        'vendor/lib/lib_SoundAlive_SRC384_ver320.so',
    ): blob_fixup()
        .add_needed('libc++.so'),
    (
        'vendor/lib/libaudio_soundtrigger.so',
        'vendor/lib/libaudioroute.universal7904.so',
        'vendor/lib/soundfx/libaudioeffectoffload.so',
    ): blob_fixup()
        .replace_needed('libtinyalsa.so', 'libtinyalsa.universal7904.so'),
    (
        'vendor/lib/libwvhidl.so',
        'vendor/lib/mediadrm/libwvdrmengine.so',
    ): blob_fixup()
        .replace_needed('libprotobuf-cpp-lite-3.9.1.so', 'libprotobuf-cpp-full-3.9.1.so')
        .add_needed('libcrypto_shim.so'),
    'vendor/lib64/hw/vendor.samsung.hardware.gnss@2.0-impl.so': blob_fixup()
        .remove_needed('libhwbinder.so'),
}  # fmt: skip

module = ExtractUtilsModule(
    'universal7904-common',
    'samsung',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
