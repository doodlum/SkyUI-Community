"""Exercise the build pipeline in temporary directories, without a game install."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
import zipfile


ROOT = Path(__file__).resolve().parents[1]


class BuildSmoke(unittest.TestCase):
    def setUp(self):
        (ROOT / "build").mkdir(exist_ok=True)
        temp = tempfile.TemporaryDirectory(prefix="smoke test ", dir=ROOT / "build")
        self.addCleanup(temp.cleanup)
        self.build = Path(temp.name)

    def cmake(self, *args):
        subprocess.run(["cmake", *args], cwd=self.build, check=True)

    def test_build_paths(self):
        # Use the real helpers and presets with a configuration-only project.
        (self.build / "cmake").mkdir()
        for name in ("Build.bat", "build.sh", "CMakePresets.json", "cmake/BuildPaths.cmake"):
            shutil.copy(ROOT / name, self.build / name)
        (self.build / "CMakeLists.txt").write_text(
            'cmake_minimum_required(VERSION 4.2)\n'
            'project(Paths LANGUAGES NONE)\n'
            'include(cmake/BuildPaths.cmake)\n'
            'file(WRITE "${CMAKE_BINARY_DIR}/paths.txt" "${SkyrimSE_PATH}\\n${MOD_DEBUG_PATH}\\n")\n'
        )
        game = self.build / "Steam Library" / "Skyrim Special Edition"
        game.mkdir(parents=True)
        (game / "SkyrimSE.exe").touch()
        mod = self.build / "Моды" / "SkyUI = dev"
        mod.mkdir(parents=True)
        (self.build / ".env").write_text(
            f'# [Local paths]\nSkyrimSE_PATH = "{game}"\nMOD_DEBUG_PATH=\'{mod}\'\n'
            'IGNORED=$(touch unexpected)\n', encoding="utf-8-sig"
        )
        env = {k: v for k, v in os.environ.items() if k.lower() not in ("skyrimse_path", "mod_debug_path")}
        helper = ["cmd", "/d", "/c", "Build.bat", "debug"] if os.name == "nt" else ["bash", "build.sh", "debug"]
        paths = self.build / "build/debug/paths.txt"
        for command in (helper, ["cmake", "--preset", "debug"]):
            for override, expected in (("", mod), (str(self.build), self.build)):
                with self.subTest(command=command, override=override):
                    env["MOD_DEBUG_PATH"] = override
                    subprocess.run(command, cwd=self.build, env=env, stdin=subprocess.DEVNULL, check=True)
                    actual = paths.read_text(encoding="utf-8").splitlines()
                    self.assertEqual(actual, [game.as_posix(), expected.as_posix()])
                    self.assertFalse((self.build / "unexpected").exists())

    def test_swf(self):
        def build(patch):
            self.cmake("-S", ROOT, "-B", self.build, "-DSKYUI_INTERFACE_ONLY=ON",
                       f"-DENABLE_FPS_PATCH={patch}")
            self.cmake("--build", self.build, "--target", "AS_skyui_bottombar", "AS_skyui_buttonart")

        build("OFF")
        interface = self.build / "interface"
        menu = interface / "skyui/bottombar.swf"
        art = interface / "skyui/buttonart.swf"
        base = interface / "base/skyui/bottombar.swf"
        self.assertFalse((interface / "base/skyui/buttonart.swf").exists())
        self.assertFalse((self.build / "_staging/xml").exists())
        original = menu.read_bytes()
        self.assertNotEqual(original, base.read_bytes())
        times = [f.stat().st_mtime_ns for f in (menu, art, base)]

        build("OFF")
        self.assertEqual(times, [f.stat().st_mtime_ns for f in (menu, art, base)])
        build("ON")
        self.assertNotEqual(original, menu.read_bytes())
        self.assertEqual(times[1], art.stat().st_mtime_ns)
        self.assertFalse((self.build / "_staging/xml/skyui/buttonart.xml").exists())
        build("OFF")
        self.assertEqual(original, menu.read_bytes())

    def test_deploy_and_package(self):
        data = self.build / "data"
        data.mkdir()
        esp = data / "SkyUI_SE.esp"
        esp.write_bytes(b"esp")
        binary = self.build / "out"
        scripts = binary / "Scripts"
        scripts.mkdir(parents=True)
        pex = scripts / "sample.pex"
        pex.write_bytes(b"pex")
        manifest = binary / "payload.txt"
        manifest.write_text(pex.as_posix() + "\n", encoding="utf-8")
        deploy = [f"-DMANIFEST={manifest.as_posix()}", f"-DDATA_DIR={data.as_posix()}"]
        script = ROOT / "cmake/Deploy.cmake"
        debug = self.build / "mod"
        debug.mkdir()
        other = debug / "unrelated.txt"
        other.touch()
        self.cmake(*deploy, f"-DOUTPUT_DIR={debug.as_posix()}", f"-DESP={esp.as_posix()}", "-P", script)
        self.assertTrue(other.exists())
        self.assertEqual(pex.read_bytes(), (debug / "scripts/sample.pex").read_bytes())
        self.assertEqual(esp.read_bytes(), (debug / esp.name).read_bytes())

        self.cmake(*deploy, "-P", script)
        staged = binary / "_BSArchive/Scripts/sample.pex"
        self.assertEqual(pex.read_bytes(), staged.read_bytes())
        manifest.write_text("", encoding="utf-8")
        self.cmake(*deploy, "-P", script)
        self.assertFalse(staged.exists())

        bsa = binary / "SkyUI_SE.bsa"
        bsa.write_bytes(b"bsa")
        archive = self.build / "dist/test.zip"
        self.cmake(f"-DBSA_FILE={bsa.as_posix()}", f"-DESP_FILE={esp.as_posix()}",
                   f"-DZIP_OUTPUT={archive.as_posix()}", "-P", ROOT / "cmake/Package.cmake")
        with zipfile.ZipFile(archive) as package:
            self.assertCountEqual([bsa.name, esp.name], package.namelist())
            for f in (bsa, esp):
                self.assertEqual(f.read_bytes(), package.read(f.name))


if __name__ == "__main__":
    unittest.main()
