"""Controlled changes to isolated inputs for the local license checks."""
import gzip
import io
import unittest
import zipfile

from tool.license_audit import check


class BuildHostTest(unittest.TestCase):
    def test_only_snapshot_and_jni_use_host_specific_hashes(self):
        raw = check.load(check.CONFIG / 'apk-baseline.json')
        paths = {
            check.ASSETS + 'isolate_snapshot_data',
            'lib/arm64-v8a/libdartjni.so',
            'lib/armeabi-v7a/libdartjni.so',
            'lib/x86_64/libdartjni.so',
        }
        mac = check.apk_baseline('darwin-x86_64')
        linux = check.apk_baseline('linux-x86_64')
        self.assertEqual({k for k in mac if mac[k] != linux[k]}, paths)
        for key in paths:
            self.assertEqual(raw[key], {'darwin-x86_64': mac[key], 'linux-x86_64': linux[key]})
            for expected, other in ((mac, linux), (linux, mac)):
                with self.subTest(key=key, digest=expected[key]):
                    self.assertRegex(expected[key], r'^[0-9a-f]{64}$')
                    for digest in (other[key], '0' * 64):
                        with self.assertRaises(ValueError):
                            check.compare('APK', expected, {**expected, key: digest})

    def test_unknown_build_host_fails(self):
        with self.assertRaises(ValueError):
            check.apk_baseline('unknown')


class DartAuditTest(unittest.TestCase):
    def test_allowed_and_blocked_licenses(self):
        inventory = {'sample': '1.0.0'}
        check.check_csv('sample,MIT', inventory, ['MIT'])
        for report in ('', 'sample,unknown', 'sample,GPL-3.0', 'sample,MIT\nsample,MIT'):
            with self.subTest(report=report), self.assertRaises(ValueError):
                check.check_csv(report, inventory, ['MIT'])

    def test_unscanned_sources_fail(self):
        for source in ('path', 'git', 'sdk'):
            with self.subTest(source=source), self.assertRaises(ValueError):
                check.hosted_inventory([
                    {'name': 'sample', 'source': 'hosted', 'version': '1.0.0'},
                    {'name': 'extra', 'source': source, 'version': '1.0.0'},
                ], [])


class AndroidAuditTest(unittest.TestCase):
    def setUp(self):
        self.policy = check.load(check.CONFIG / 'policy.json')
        self.baseline = check.load(check.CONFIG / 'android-baseline.json')
        self.lines = [
            f'KB_LICENSE {scope} {key}'
            for key, entry in self.baseline['components'].items()
            for scope in entry['scope']
        ]

    def test_reviewed_graph_and_drift(self):
        graph = '\n'.join(self.lines)
        check.check_native(graph, self.baseline, self.policy)
        first = self.lines[0]
        changes = {
            'empty': '',
            'added': graph + '\nKB_LICENSE R example:new:1',
            'removed': '\n'.join(self.lines[1:]),
            'version': graph.replace(first, first + '.1', 1),
            'scope': graph.replace(first, first.replace(' B ', ' R ') if ' B ' in first
                                   else first.replace(' C ', ' B ').replace(' R ', ' B '), 1),
        }
        for case, changed in changes.items():
            with self.subTest(case=case), self.assertRaises(ValueError):
                check.check_native(changed, self.baseline, self.policy)

    def test_build_approval_cannot_cover_runtime(self):
        key = next(iter(self.policy['nativeApprovals']))
        self.baseline['components'][key]['scope'] = 'R'
        graph = '\n'.join(self.lines).replace('B ' + key, 'R ' + key)
        with self.assertRaisesRegex(ValueError, 'Invalid build approval'):
            check.check_native(graph, self.baseline, self.policy)

    def test_missing_approval(self):
        self.policy['nativeApprovals'].clear()
        with self.assertRaisesRegex(ValueError, 'Unapproved license'):
            check.check_native('\n'.join(self.lines), self.baseline, self.policy)


class ApkAuditTest(unittest.TestCase):
    def inventory(self, files):
        with zipfile.ZipFile(io.BytesIO(), 'w') as archive:
            for name, data in files.items():
                archive.writestr(name, data)
            return check.apk_inventory(archive)

    def test_jni_metadata_is_included_in_the_full_file_hash(self):
        key = 'lib/arm64-v8a/libdartjni.so'
        reviewed = self.inventory({key: b'code\0build-id-A'})
        changed = self.inventory({key: b'code\0build-id-B'})
        with self.assertRaises(ValueError):
            check.compare('APK', reviewed, changed)

    def test_missing_notices_and_changed_or_added_binaries(self):
        files = {
            check.ASSETS + 'NOTICES.Z': gzip.compress(b'credits'),
            'lib/arm64-v8a/libflutter.so': b'engine',
        }
        reviewed = self.inventory(files)
        for change in (
            {'lib/arm64-v8a/libflutter.so': b'engine'},
            {**files, 'lib/arm64-v8a/libflutter.so': b'changed'},
            {**files, 'lib/x86_64/libnew.so': b'new'},
            {**files, 'res/font/new.ttf': b'font'},
            {**files, check.ASSETS + 'NOTICES.Z': gzip.compress(b'changed')},
        ):
            with self.subTest(names=list(change)), self.assertRaises(ValueError):
                check.compare('APK', reviewed, self.inventory(change))
