from email.message import Message
import io
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

from links import download, parse_links
from zeromean import normalize_csv, normalize_row


ROOT = Path(__file__).resolve().parents[1]


class PythonSamplesTest(unittest.TestCase):
    def test_link_text_stays_with_its_url(self):
        html = """
            <a href="one">First <b>link</b></a>
            <a href="/two"></a>
            <a>No link</a>
            <a href="mailto:help@example.com">Email</a>
            <a href="https://[">Malformed</a>
            <a href="/three">Tea &amp; cake
        """
        self.assertEqual(
            parse_links(html, "https://example.com/path/"),
            [
                {"url": "https://example.com/path/one", "text": "First link"},
                {"url": "https://example.com/two", "text": ""},
                {"url": "https://example.com/three", "text": "Tea & cake"},
            ],
        )

    def test_download_rejects_local_files(self):
        with self.assertRaisesRegex(ValueError, "HTTP or HTTPS"):
            download("file:///etc/hosts")

    def test_download_uses_http_charset_then_html_meta_then_utf8(self):
        url = "https://example.com/"
        for content_type, meta, encoding in [
            ("text/html", '<meta charset="windows-1252">', "windows-1252"),
            ("text/html; charset=iso-8859-1", "", "windows-1252"),
            ("text/html", '<meta charset="LATIN1">', "windows-1252"),
            (
                "text/html",
                '<meta http-equiv="Content-Type" content="text/html; charset=us-ascii">',
                "windows-1252",
            ),
            (
                "text/html",
                '<meta http-equiv="Content-Type" content="text/html; charset=windows-1252">',
                "windows-1252",
            ),
            ("text/html; charset=utf-8", '<meta charset="windows-1252">', "utf-8"),
            ("text/html", '<meta charset="unknown">', "utf-8"),
        ]:
            with self.subTest(content_type=content_type, meta=meta), patch("links.build_opener") as build:
                response = build.return_value.open.return_value.__enter__.return_value
                response.headers = Message()
                response.headers["Content-Type"] = content_type
                response.read.return_value = (meta + '<a href="/tea">Café €</a>').encode(encoding)
                response.geturl.return_value = url
                self.assertEqual(download(url), [{"url": url + "tea", "text": "Café €"}])

    def test_normalizes_quoted_and_constant_rows(self):
        destination = io.StringIO()
        normalize_csv(io.StringIO('"1.5",2.5\n\n7,7\n'), destination)
        self.assertEqual(destination.getvalue(), "-1.0,1.0\n0.0,0.0\n")

    def test_normalizes_large_numbers(self):
        result = normalize_row([-1.7e308, 1.7e308, 1.7e308])
        self.assertAlmostEqual(result[0], -(2 ** 0.5))
        self.assertAlmostEqual(sum(result), 0)

    def test_invalid_numeric_input(self):
        with self.assertRaisesRegex(ValueError, "line 2"):
            normalize_csv(io.StringIO("3,4\nNaN,1\n"), io.StringIO())

    def test_normalization_cli_accepts_utf8_bom(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "data.csv"
            source.write_text("1,2\n", encoding="utf-8-sig")
            result = subprocess.run(
                [sys.executable, ROOT / "zeromean.py", source],
                capture_output=True,
                text=True,
                check=False,
            )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, "-1.0,1.0\n")


class NativeSamplesTest(unittest.TestCase):
    def run_sample(self, name, *args, data=None):
        return subprocess.run(
            [ROOT / "build" / name, *args], input=data, capture_output=True, check=False
        )

    def test_ciphers_known_outputs_and_round_trip(self):
        caesar = self.run_sample("encrypt", "e", "caesar", data=b"Az, by!\n")
        self.assertEqual((caesar.returncode, caesar.stdout), (0, b"Ed, fc!\n"))
        vigenere = self.run_sample("encrypt", "e", "LEMON", data=b"Attack at dawn!")
        self.assertEqual((vigenere.returncode, vigenere.stdout), (0, b"Lxfopv ef rnhr!"))
        source = bytes(range(256)) * 140
        ciphertext = self.run_sample("encrypt", "e", "test", data=source)
        self.assertEqual(ciphertext.returncode, 0)
        restored = self.run_sample("encrypt", "d", "test", data=ciphertext.stdout)
        self.assertEqual((restored.returncode, restored.stdout), (0, source))
        invalid = self.run_sample("encrypt", "e", "1bad", data=b"example")
        self.assertNotEqual(invalid.returncode, 0)
        self.assertEqual(invalid.stdout, b"")

    def test_reverse_keeps_spaces(self):
        result = self.run_sample("reversestring", data=b"hello world  \n")
        self.assertEqual((result.returncode, result.stdout), (0, b"  dlrow olleh\n"))

    def test_scheduler_persists_assignments_and_respects_levels(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "jobs.list"
            source.write_text("1 1 9\n2 2 4\n\n3 1 3\n4 2 5\n5 3 2\n", encoding="utf-8")
            result = self.run_sample("program19", source)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(
                result.stdout.decode().splitlines(),
                [
                    "Crew 1",
                    "[Start= 0, End= 9, Level= 1, Id= 1]",
                    "Crew 2",
                    "[Start= 0, End= 4, Level= 2, Id= 2]",
                    "Crew 3",
                    "[Start= 0, End= 3, Level= 1, Id= 3]",
                    "[Start= 3, End= 8, Level= 2, Id= 4]",
                    "[Start= 8, End= 10, Level= 3, Id= 5]",
                ],
            )

    def test_scheduler_reports_bad_rows_and_unqualified_jobs(self):
        for row, message in [("10 2", b"invalid job"), ("10 4 5", b"no qualified crew")]:
            with self.subTest(row=row), tempfile.TemporaryDirectory() as directory:
                source = Path(directory) / "jobs.list"
                source.write_text(row, encoding="utf-8")
                result = self.run_sample("program19", source)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(message, result.stderr)
                self.assertEqual(result.stdout, b"")


class SqlRelationshipTest(unittest.TestCase):
    def test_winners_reference_real_casting_and_award_ids(self):
        sql = (ROOT / "projectSQLrevised.sql").read_text(encoding="utf-8")
        sql = re.sub(r"--[^\n]*", "", sql)
        sql = re.sub(r"^WHENEVER .*\n", "", sql, flags=re.MULTILINE)
        sql = re.sub(r"\bDATE ('\d{4}-\d{2}-\d{2}')", r"\1", sql)
        with sqlite3.connect(":memory:") as db:
            db.execute("PRAGMA foreign_keys = ON")
            for statement in sql.split(";"):
                statement = statement.strip()
                if statement.upper().startswith(("CREATE ", "INSERT ")):
                    db.execute(statement)
            self.assertEqual(
                db.execute(
                    "SELECT award_name FROM festival_awards WHERE festival_name = 'Cavan'"
                ).fetchall(),
                [("Best Play",)],
            )
            with self.assertRaises(sqlite3.IntegrityError):
                db.execute("INSERT INTO winners VALUES (101,999,1,1,1)")
