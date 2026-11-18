#!/usr/bin/env python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Insert a Samsung DTBH image into a header v0 boot image.
#
# The bootloader reads the dt size from the header_version field and the
# dt payload right after the second stage, the same layout the old
# mkbootimg --dt produced.

import argparse
import hashlib
import struct


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--input', required=True)
    parser.add_argument('--dt', required=True)
    parser.add_argument('--output', required=True)
    args = parser.parse_args()

    with open(args.input, 'rb') as f:
        img = f.read()
    with open(args.dt, 'rb') as f:
        dt = f.read()

    if img[:8] != b'ANDROID!':
        raise SystemExit('not an Android boot image')
    (kernel_size, _, ramdisk_size, _, second_size, _, _, page_size,
     header_version) = struct.unpack_from('<9I', img, 8)
    if header_version != 0:
        raise SystemExit('boot image header v%d already set' % header_version)
    if not dt:
        raise SystemExit('empty dt image')

    def pad(n):
        return (n + page_size - 1) // page_size * page_size

    pos = page_size
    kernel = img[pos:pos + kernel_size]
    pos += pad(kernel_size)
    ramdisk = img[pos:pos + ramdisk_size]
    pos += pad(ramdisk_size)
    second = img[pos:pos + second_size]
    pos += pad(second_size)
    if any(img[pos:]):
        raise SystemExit('unexpected data after the second stage')

    header = bytearray(img[:page_size])
    struct.pack_into('<I', header, 40, len(dt))
    sha = hashlib.sha1()
    for blob in (kernel, ramdisk, second, dt):
        sha.update(blob)
        sha.update(struct.pack('<I', len(blob)))
    header[576:608] = sha.digest() + b'\0' * 12

    def padded(blob):
        return blob + b'\0' * (pad(len(blob)) - len(blob))

    with open(args.output, 'wb') as f:
        f.write(bytes(header) + padded(kernel) + padded(ramdisk) +
                padded(second) + padded(dt))


if __name__ == '__main__':
    main()
