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


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--research-root', type=Path, required=True)
    parser.add_argument('--firmware', type=Path, required=True)
    parser.add_argument('--nor', type=Path, required=True)
    parser.add_argument('--flutter', required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    sys.path.insert(0, str(args.research_root / 'v7' / 'tools'))
    from compare_stock import STOCK_HASH
    from fwtool import unpack_firmware
    from replay_bluetooth import Factory, R, crc16, frame, unpack
    from replay_bt_accessory import Original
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

    def reboot(machine, request):
        image = bytes(machine.nor)
        machine.uc.mem_map(0xE000E000, 0x1000)
        reset_request = []

        def system_reset(uc, access, address, size, value, context):
            reset_request.append((size, value))
            uc.reg_write(UC_ARM_REG_PC, machine.stop_pc)
            uc.emu_stop()

        machine.uc.hook_add(unicorn.UC_HOOK_MEM_WRITE, system_reset,
                            begin=0xE000ED0C, end=0xE000ED0C)
        assert not machine.send(request)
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
            K10_STOCK_REPLAY_PORT=str(server.getsockname()[1]))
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
                        initial = bytes(image)
                        machine = connect(image)
                        results[current] = {'commands': [], 'snapshots': []}
                        connection.sendall((json.dumps({'selected': current}) + '\n').encode())
                    elif 'request' in event:
                        request = bytes.fromhex(event['request'])
                        command, payload = unpack(request)
                        assert command in (0x02BC, 0x02C3, 0x02C5, 0x05DD)
                        if command in (0x02C3, 0x02C5):
                            address, count = struct.unpack_from('<IH', payload)
                            assert address in (0x1E000, 0x1E080) and count == 128
                        results[current]['commands'].append(hex(command))
                        if command == 0x05DD:
                            assert not payload
                            machine = reboot(machine, request)
                            response = {'written': len(request)}
                        else:
                            reply = machine.send(request)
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
                        assert runtime_source == (1 if event['snapshot'] == 'saved_phone' else int(event['source']))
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
                        if event['snapshot'] == 'synced_phone':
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
            for path in [Path('lib/k10_aprs_cps.dart'),
                         Path('lib/k10_aprs_settings.dart'),
                         Path('lib/tnc_framing.dart'),
                         Path('tool/k10_stock_replay_test.dart')]
        },
        'unicorn_version': unicorn.__version__,
        'scope': 'Stock MCU instructions, USART3/DMA CPS and in-memory NOR; stop before RF send.',
        'physical_transmission': False,
        'input_files_unchanged': True,
        'cases': results,
    }
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')
    print(f'PASS: {len(results)} stock-firmware cases; report: {args.output}')


if __name__ == '__main__':
    main()
