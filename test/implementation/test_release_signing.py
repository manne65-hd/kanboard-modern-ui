"""Exercise the release helper without invoking Flutter or opening a keystore."""

import os
import unittest
from unittest.mock import patch

from tool import build_release


class ReleaseHelperTest(unittest.TestCase):
    def setUp(self):
        def mock(target, **kwargs):
            item = patch("tool.build_release." + target, **kwargs)
            self.addCleanup(item.stop)
            return item.start()

        env = patch.dict(os.environ, {"KB_MUI_STORE_PASSWORD": "stale"})
        env.start()
        self.addCleanup(env.stop)
        mock("os.chdir")
        self.store = mock("Path.is_file", return_value=True)
        self.tty = mock("sys.stdin.isatty", return_value=True)
        self.prompt = mock("getpass.getpass", side_effect=["/example.jks", "example", "first", "second"])
        self.resolve = mock("subprocess.run")
        self.build = mock("os.execvpe")
        mock("warnings.simplefilter")

    def test_password_only_in_build_environment(self):
        def check_dependencies(*args, **kwargs):
            self.prompt.assert_not_called()
            self.assertNotIn("KB_MUI_STORE_PASSWORD", os.environ)

        self.resolve.side_effect = check_dependencies
        build_release.main()
        self.resolve.assert_called_once()
        executable, args, env = self.build.call_args.args
        self.assertEqual(executable, "flutter")
        self.assertEqual(args, ["flutter", "build", "appbundle", "--release", "--no-pub"])
        self.assertEqual(env["KB_MUI_STORE_PASSWORD"], "first")
        self.assertEqual(env["KB_MUI_KEY_PASSWORD"], "second")
        self.assertEqual(env["KB_MUI_UPLOAD_STORE"], "/example.jks")
        self.assertEqual(env["KB_MUI_UPLOAD_ALIAS"], "example")
        self.assertNotIn("KB_MUI_STORE_PASSWORD", os.environ)
        for option in ("daemon", "configuration-cache", "caching"):
            self.assertIn(f"-Dorg.gradle.{option}=false", env["GRADLE_OPTS"])

    def test_missing_store_or_terminal_prevents_signing(self):
        self.tty.return_value = False
        with self.assertRaises(SystemExit):
            build_release.main()
        self.prompt.assert_not_called()
        self.tty.return_value = True
        self.store.return_value = False
        with self.assertRaises(SystemExit):
            build_release.main()
        self.prompt.assert_called_once()
        self.build.assert_not_called()

    def test_empty_cancelled_or_visible_prompt_stops_build(self):
        for failure in ("", EOFError, KeyboardInterrupt, build_release.getpass.GetPassWarning):
            self.prompt.side_effect = ["/example.jks", "example", "first", failure]
            with self.assertRaises(SystemExit):
                build_release.main()
        self.build.assert_not_called()
