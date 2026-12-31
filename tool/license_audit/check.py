"""Verify hosted Dart packages, Android classpaths and a fresh debug APK."""
import gzip
import hashlib
import json
import os
from pathlib import Path
import platform
import subprocess
import sys
import tempfile
from urllib.parse import urlparse
import zipfile
from urllib.request import url2pathname

TOOL = Path(__file__).resolve().parent
ROOT = TOOL.parents[1]
CONFIG = ROOT / 'config/licenses'
APK = ROOT / 'build/app/outputs/flutter-apk/app-debug.apk'
ASSETS = 'assets/flutter_assets/'


def load(path):
    return json.loads(path.read_text(encoding='utf-8'))


def run(*args, cwd=ROOT, env=None, capture=False):
    result = subprocess.run(args, cwd=cwd, env=env, text=True,
                            stdout=subprocess.PIPE if capture else None)
    if result.returncode:
        if result.stdout:
            print(result.stdout, file=sys.stderr)
        raise ValueError(f"{' '.join(map(str, args))} failed ({result.returncode})")
    return result.stdout


def compare(label, expected, actual):
    changes = []
    for key in sorted(expected.keys() | actual.keys()):
        if key not in actual:
            changes.append(f'removed: {key}')
        elif key not in expected:
            changes.append(f'added: {key} {actual[key]}')
        elif expected[key] != actual[key]:
            changes.append(f'changed: {key} {expected[key]} -> {actual[key]}')
    if not expected or changes:
        raise ValueError(f'{label} requires review:\n' + '\n'.join(changes))


def hosted_inventory(packages, sdk_names):
    hosted, sdk = {}, []
    for package in packages:
        source, name = package['source'], package['name']
        if source == 'hosted':
            hosted[name] = package['version']
        elif source == 'sdk':
            sdk.append(name)
        elif source != 'root':
            raise ValueError(f'Unreviewed source for {name}: {source}')
    if sorted(sdk) != sorted(sdk_names) or not hosted:
        raise ValueError(f'Unexpected SDK or empty hosted inventory: {sdk}')
    return hosted


def check_csv(output, hosted, allowed):
    found = set()
    for line in output.splitlines():
        name, _, license_id = line.partition(',')
        if name in hosted:
            if license_id not in allowed or name in found:
                raise ValueError(f'Unexpected license result: {line}')
            found.add(name)
    if found != hosted.keys():
        raise ValueError(f'Missing license results: {sorted(hosted.keys() - found)}')


def check_dart(policy):
    run('dart', 'pub', 'get', '--enforce-lockfile', cwd=TOOL)
    sdk = json.loads(run('flutter', '--version', '--machine', capture=True))
    if (sdk['frameworkVersion'], sdk['engineRevision']) != (policy['flutter'], policy['engine']):
        raise ValueError('Flutter SDK or engine changed. Review the SDK and bundled notices.')
    with tempfile.TemporaryDirectory() as home:
        # Keep automatic CLI shell completion and preferences away from the real HOME.
        cache = load(ROOT / '.dart_tool/package_config.json')['pubCache']
        env = dict(os.environ, HOME=home, PUB_CACHE=url2pathname(urlparse(cache).path), CI='true')
        for directory in (TOOL, ROOT):
            command = 'dart' if directory == TOOL else 'flutter'
            deps = json.loads(run(command, 'pub', 'deps', '--json', cwd=directory, capture=True))
            hosted = hosted_inventory(deps['packages'], [] if directory == TOOL else policy['sdkPackages'])
            if directory == TOOL and hosted.get('very_good_cli') != policy['checker']:
                raise ValueError('Unexpected very_good_cli version')
            output = run('dart', 'run', 'very_good_cli:very_good', 'packages', 'check',
                         'licenses', '--dependency-type=direct-main,direct-dev,transitive,direct-overridden',
                         '--allowed=' + ','.join(policy['allowed']), '--reporter=csv',
                         str(directory), cwd=TOOL, env=env, capture=True)
            check_csv(output, hosted, policy['allowed'])
            print(f"{deps['root']}: verified {len(hosted)} hosted packages")


def check_native(output, baseline, policy):
    actual = {}
    for line in output.splitlines():
        if line.startswith('KB_LICENSE '):
            _, scope, coordinate = line.split()
            actual.setdefault(coordinate, set()).add(scope)
    expected = baseline['components']
    compare('Gradle dependencies', {k: v['scope'] for k, v in expected.items()},
            {k: ''.join(sorted(v)) for k, v in actual.items()})
    approvals = policy['nativeApprovals']
    unused = set(approvals) - expected.keys()
    if unused:
        raise ValueError(f'Stale build approvals: {sorted(unused)}')
    for coordinate, entry in expected.items():
        license_id = entry['license']
        if coordinate in approvals:
            record = approvals[coordinate]
            if (entry['scope'] != 'B' or record['scope'] != entry['scope']
                    or record['license'] != license_id or not license_id
                    or license_id.lower() == 'unknown'
                    or not all(record.get(k) for k in ('approver', 'date', 'reference', 'reason'))):
                raise ValueError(f'Invalid build approval: {coordinate}')
        elif license_id == 'metadata-only' and '.gradle.plugin:' in coordinate:
            continue
        elif license_id == 'Flutter SDK and engine notices' and coordinate.startswith('io.flutter:'):
            continue
        elif license_id not in policy['allowed']:
            raise ValueError(f'Unapproved license for {coordinate}: {license_id}')
    print(f'Gradle: verified {len(actual)} coordinates and scopes')


def apk_inventory(archive):
    inventory = {}
    for path in archive.namelist():
        if path.startswith(('assets/', 'lib/')) or path.lower().endswith(
                ('.so', '.ttf', '.otf', '.woff', '.woff2', '.png', '.jpg', '.webp',
                 '.gif', '.wav', '.mp3', '/ic_launcher.xml')):
            if path in inventory:
                raise ValueError(f'Duplicate APK entry: {path}')
            if path == ASSETS + 'kernel_blob.bin':
                inventory[path] = 'app-code'
                continue
            data = archive.read(path)
            if path == ASSETS + 'NOTICES.Z':
                data = gzip.decompress(data)
            inventory[path] = hashlib.sha256(data).hexdigest()
    return inventory


def apk_baseline(host):
    # Select one full-file digest per build host, never a union of allowed hashes.
    baseline = load(CONFIG / 'apk-baseline.json')
    for path, hashes in baseline.items():
        if isinstance(hashes, dict):
            if host not in hashes:
                raise ValueError(f'{path} requires review for {host}')
            baseline[path] = hashes[host]
    return baseline


def check_apk(policy):
    with zipfile.ZipFile(APK) as archive:
        actual = apk_inventory(archive)
        compare('APK contents', apk_baseline(f'{sys.platform}-{platform.machine()}'), actual)
        for path in policy['noticeAssets']:
            if archive.read(ASSETS + path) != (ROOT / path).read_bytes():
                raise ValueError(f'Packaged notice differs from source: {path}')
    print(f'APK: verified {len(actual)} entries including notices and native libraries')


def main():
    policy = load(CONFIG / 'policy.json')
    check_dart(policy)
    # Flutter creates the ignored wrapper and local.properties on fresh checkouts.
    run('flutter', 'build', 'apk', '--debug', '--no-pub')
    studio_jdk = Path("/Applications/Android Studio.app/Contents/jbr/Contents/Home")
    if studio_jdk.is_dir():
        os.environ.setdefault("JAVA_HOME", str(studio_jdk))
    graph = run('./gradlew', '--no-configuration-cache', '--console=plain',
                '-I', TOOL / 'inventory.gradle', ':app:licenseInventory',
                cwd=ROOT / 'android', capture=True)
    check_native(graph, load(CONFIG / 'android-baseline.json'), policy)
    check_apk(policy)


if __name__ == '__main__':
    try:
        main()
    except (ValueError, KeyError, OSError, zipfile.BadZipFile) as error:
        sys.exit(f'License audit failed: {error}')
