"""Run current Flutter CPS against archived stock K10 instructions, offline."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import socket
import struct
import subprocess
import sys
import tempfile


def digest(data):
    return hashlib.sha256(data).hexdigest()


def history_slot(sequence, seconds, kind, info):
    page = bytearray(256)
    struct.pack_into('<II', page, 0, sequence, seconds)
    page[20] = kind
    frame = (bytes(c << 1 for c in b'APRS  ') + b'\x60'
             + bytes(c << 1 for c in b'N0CALL') + b'\x63\x03\xf0' + info)
    page[24:24 + len(frame)] = frame
    return page


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--research-root', type=Path, required=True)
    parser.add_argument('--firmware', type=Path, required=True)
    parser.add_argument('--nor', type=Path, required=True)
    parser.add_argument('--flutter', required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--usb', action='store_true')
    args = parser.parse_args()
    sys.path.insert(0, str(args.research_root / 'v7' / 'tools'))
    from compare_stock import STOCK_HASH
    from fwtool import unpack_firmware
    from replay_bluetooth import Factory, R, crc16, frame, unpack
    from replay_bt_accessory import Original
    from replay_cps import FRAME, Stock
    import unicorn
    from unicorn.arm_const import UC_ARM_REG_PC

    container = args.firmware.read_bytes()
    firmware = unpack_firmware(container)
    baseline = args.nor.read_bytes()
    assert firmware.version == '8.01.49'
    assert digest(firmware.raw) == STOCK_HASH
    assert len(baseline) == 4 * 1024 * 1024
    app = Path(__file__).resolve().parents[1]

    def connect(image):
        if args.usb:
            machine = Stock(firmware.raw, bytearray(image))
            machine.uc.mem_map(0x40000000, 0x30000)
            machine.uc.mem_map(0x50000000, 0x2000)
            machine.uc.hook_add(unicorn.UC_HOOK_CODE, machine.skip,
                                begin=0x0801D6EC, end=0x0801D6EC)
            machine.run(0x0800F704, max_instructions=200000)
            return machine
        machine = Factory(firmware.raw, bytearray(image))
        machine.send(frame(0x322))
        machine.send(frame(0x323, b'\x01\x00\x00\x00'))
        return machine

    def inspect(machine):
        before = bytes(machine.nor)
        runtime = bytes(machine.uc.mem_read(0x200029DC, 14))
        altitude, latitude, longitude, north, east = struct.unpack('<IIIcc', runtime)
        machine.run(0x08005280, 0x080052CC,
                    registers=[(R[0], 1)], max_instructions=400000)
        address, count = [machine.uc.reg_read(register) for register in R[:2]]
        assert address == 0x2000336C and 20 < count <= 330
        packet = bytes(machine.uc.mem_read(address, count))
        assert crc16(packet) == 0x0F47
        offset = 0
        while not packet[offset + 6] & 1:
            offset += 7
        offset += 9
        assert bytes(machine.nor) == before
        return {
            'runtime_hemispheres': (north + east).decode('ascii'),
            'runtime_latitude': latitude,
            'runtime_longitude': longitude,
            'runtime_altitude': altitude,
            'beacon_information': packet[offset:-2].decode('ascii'),
            'beacon_frame_with_fcs': packet.hex(),
            'inspection_nor_unchanged': True,
        }

    def send(machine, request, body):
        if not args.usb:
            return machine.send(request)
        assert FRAME(body) == request
        try:
            return machine.send(body)
        except unicorn.UcError as error:
            raise RuntimeError(
                f'CPS dispatch {body[:2].hex()} at PC {machine.uc.reg_read(UC_ARM_REG_PC):08x}'
            ) from error

    def reboot(machine, request, body):
        image = bytes(machine.nor)
        machine.uc.mem_map(0xE000E000, 0x1000)
        reset_request = []

        def system_reset(uc, access, address, size, value, context):
            reset_request.append((size, value))
            uc.reg_write(UC_ARM_REG_PC, machine.stop_pc)
            uc.emu_stop()

        machine.uc.hook_add(unicorn.UC_HOOK_MEM_WRITE, system_reset,
                            begin=0xE000ED0C, end=0xE000ED0C)
        if args.usb:
            try:
                send(machine, request, body)
            except AssertionError:
                assert machine.reply is None
        else:
            assert not send(machine, request, body)
        assert reset_request == [(4, 0x05FA0004)]
        assert bytes(machine.nor) == image
        return connect(image)

    results = {}
    process = None
    with tempfile.TemporaryFile(mode='w+') as log, socket.socket() as server:
        server.bind(('127.0.0.1', 0))
        server.listen(1)
        server.settimeout(45)
        environment = dict(os.environ,
            K10_STOCK_REPLAY_PORT=str(server.getsockname()[1]),
            K10_STOCK_REPLAY_USB='1' if args.usb else '0')
        process = subprocess.Popen([
            args.flutter, 'test', '--no-pub', '--reporter', 'expanded',
            'tool/k10_stock_replay_test.dart',
        ], cwd=app, env=environment, stdout=log, stderr=subprocess.STDOUT)
        try:
            connection, _ = server.accept()
            connection.settimeout(30)
            with connection, connection.makefile('r', encoding='utf-8') as wire:
                machine = None
                current = None
                initial = None
                for line in wire:
                    event = json.loads(line)
                    if 'select' in event:
                        current = event['select']
                        image = bytearray(baseline)
                        image[0x1E005] = 1
                        image[0x1E024] = 0
                        image[0x1E020:0x1E022] = bytes(event['hemispheres'])
                        struct.pack_into('<III', image, 0x1E014,
                                         38, 31123456, 120490200)
                        image[0x1E028:0x1E02E] = b'N0CALL'
                        if args.usb:
                            image[0x11001] = 5
                            image[64:128] = bytes(64)
                            struct.pack_into('<I', image, 64, 43312500)
                        image[0x22000:0x2E000] = b'\xFF' * 0xC000
                        for address, sequence, seconds, kind, info in (
                            (0x22000, 0x7FFFFFFF, 1700000000, 0, b'!4512.00N/12015.00E>old'),
                            (0x22300, 0, 1700000060, 0, b'!4512.00N/12015.00E>' + b'Z' * 110),
                            (0x26000, 15, 1700000060, 2, b':N2ABC    :stored hello{42'),
                            (0x2A000, 3, 1700000060, 2, b':N3ABC    :stored reply{43'),
                        ):
                            image[address:address + 256] = history_slot(sequence, seconds, kind, info)
                        initial = bytes(image)
                        machine = connect(image)
                        results[current] = {'commands': [], 'snapshots': []}
                        connection.sendall((json.dumps({'selected': current}) + '\n').encode())
                    elif 'request' in event:
                        request = bytes.fromhex(event['request'])
                        if args.usb:
                            key = bytes.fromhex('16 6c 14 e6 2e 91 0d 40 21 35 d5 40 13 03 e9 80')
                            body = bytes(byte ^ key[index % len(key)]
                                         for index, byte in enumerate(request[4:-4]))
                            command, = struct.unpack_from('<H', body)
                            payload = body[4:]
                            assert FRAME(body) == request
                        else:
                            command, payload = unpack(request)
                            body = request[4:-4]
                        assert command in (0x02BC, 0x02C3, 0x02C5, 0x05DD)
                        if command in (0x02C3, 0x02C5):
                            address, count = struct.unpack_from('<IH', payload)
                            history_read = (command == 0x02C3
                                            and address in range(0x22000, 0x2E000, 128)
                                            and count in (8, 128))
                            channel_read = args.usb and command == 0x02C3 and address == 0x11000
                            channel_access = args.usb and address == 64 and count == 64
                            assert channel_access or history_read or (
                                count == 128 and (address in (0x1E000, 0x1E080) or channel_read))
                        results[current]['commands'].append(hex(command))
                        if command == 0x05DD:
                            assert not payload
                            machine = reboot(machine, request, body)
                            response = {'written': len(request)}
                        else:
                            before = bytes(machine.nor) if command == 0x02C5 and address == 64 else None
                            reply = send(machine, request, body)
                            if before is not None:
                                expected = bytearray(before)
                                expected[64 + 0x08] = 2
                                expected[64 + 0x09] = 3
                                expected[64 + 0x3D] = 1
                                assert machine.nor == expected
                                initial = initial[:64] + bytes(expected[64:128]) + initial[128:]
                            if not args.usb:
                                assert unpack(reply)[0] == command + 1
                            response = {'reply': reply.hex()}
                        connection.sendall((json.dumps(response) + '\n').encode())
                    elif 'snapshot' in event:
                        image = bytes(machine.nor)
                        block = image[0x1E000:0x1E100]
                        assert block == bytes.fromhex(event['bytes'])
                        assert image[:0x1E000] == initial[:0x1E000]
                        assert image[0x1E100:] == initial[0x1E100:]
                        if event['snapshot'] == 'read':
                            assert image == initial
                        editable = {5, *range(0x14, 0x22)}
                        assert all(value == initial[0x1E000 + offset]
                                   for offset, value in enumerate(block)
                                   if offset not in editable)
                        snapshot = {key: value for key, value in event.items() if key != 'bytes'}
                        runtime_source = machine.uc.mem_read(0x200029CD, 1)[0]
                        snapshot['runtime_source'] = runtime_source
                        assert runtime_source == (
                            1 if event['snapshot'] == 'saved_phone' else int(event['source'])
                        ), (event['snapshot'], runtime_source)
                        if event['source'] == '1':
                            snapshot.update(inspect(machine))
                            negative = snapshot['runtime_hemispheres'] == 'SW'
                            stored_negative = event['latitude'].startswith('-')
                            if event['snapshot'] == 'saved_fixed':
                                assert stored_negative and not negative
                                assert snapshot['runtime_latitude'] == 31123456
                                assert snapshot['runtime_longitude'] == 120490200
                                assert snapshot['runtime_altitude'] == 38
                            else:
                                assert stored_negative == negative == event['longitude'].startswith('-')
                            if event['snapshot'] == 'applied_fixed':
                                assert snapshot['runtime_latitude'] == 32245000
                                assert snapshot['runtime_longitude'] == 121075000
                                assert snapshot['runtime_altitude'] == 57
                                assert '3224.50S' in snapshot['beacon_information']
                                assert '12107.50W' in snapshot['beacon_information']
                        if event['snapshot'] == 'applied_phone':
                            assert machine.uc.mem_read(0x20000164, 1)[0] == 0
                        if event['snapshot'] == 'synced_phone' and args.usb:
                            assert machine.uc.mem_read(0x20000164, 1)[0] == 1
                            assert struct.unpack('<III', machine.uc.mem_read(0x200002DC, 12)) == (
                                38, 31123456, 120490200)
                            assert bytes(machine.uc.mem_read(0x200002E8, 2)) == b'SW'
                        if event['snapshot'] == 'synced_phone' and not args.usb:
                            snapshot['phone_menu'] = [
                                Original.display(machine, 4, axis).replace('\x7f', '°')
                                for axis in (0, 1)]
                            assert snapshot['phone_menu'] == ["S31°12'20\"", "W120°49'01\""]
                        snapshot['bytes_outside_aprs_preserved'] = True
                        results[current]['snapshots'].append(snapshot)
                    else:
                        assert event == {'complete': True}
                        break
            assert process.wait(timeout=30) == 0
            assert set(results) == {'numeric_zero', 'numeric_one', 'ascii_ne', 'ascii_sw'}
        except BaseException:
            process.kill()
            process.wait()
            log.seek(0)
            print(log.read(), file=sys.stderr)
            raise

    assert args.firmware.read_bytes() == container
    assert args.nor.read_bytes() == baseline
    report = {
        'firmware_version': firmware.version,
        'firmware_container_sha256': digest(container),
        'firmware_raw_sha256': digest(firmware.raw),
        'nor_sha256': digest(baseline),
        'app_commit': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=app, text=True).strip(),
        'app_sources_sha256': {
            str(path): digest((app / path).read_bytes())
            for path in [Path('lib/data/devices/k10/k10_aprs_cps.dart'),
                         Path('lib/model/device/k10_aprs_config.dart'),
                         Path('lib/domain/radio/tnc_framing.dart'),
                         Path('tool/k10_stock_replay_test.dart')]
        },
        'unicorn_version': unicorn.__version__,
        'scope': 'Stock MCU instructions, BLE USART3 or USB CDC CPS and in-memory NOR; stop before RF send.',
        'transport': 'USB CDC' if args.usb else 'BLE USART3',
        'physical_transmission': False,
        'input_files_unchanged': True,
        'cases': results,
    }
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')
    print(f'PASS: {len(results)} stock-firmware cases; report: {args.output}')


if __name__ == '__main__':
    main()
