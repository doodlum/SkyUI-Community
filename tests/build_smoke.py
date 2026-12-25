"""Exercise the build pipeline in temporary directories, without a game install."""

from pathlib import Path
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
