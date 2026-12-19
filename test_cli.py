import unittest
import uuid
from unittest.mock import patch
import cli


class TestCLI(unittest.TestCase):
    def run_cli(self, *args):
        with patch("sys.argv", ["tool", *args]):
            return cli.main()

    def test_budget(self):
        with patch.object(cli.sdk.Client, "_call", return_value={"credits": 12, "currency": "ai_credits"}) as call, patch.dict(cli.os.environ, CORMAK_API_KEY="ck_live_"+"0"*64):
            with self.assertRaises(cli.sdk.CormakError):
                self.run_cli("generate", "--prompt", "boat", "--max-credits", "1")
            call.assert_called_once()
            self.assertEqual(call.call_args.args[0], "/quote")

    def test_submit(self):
        with patch.object(cli.sdk, "Client") as client:
            client.return_value.submit.return_value = {"id": "job", "output": {"url": "private"}}
            uid = uuid.uuid4()
            result = self.run_cli("generate", "--prompt", "boat", "--max-credits", "30", "--request-id", str(uid))
            self.assertEqual(result, {"id": "job", "status": None})
            self.assertEqual(client.return_value.submit.call_args.kwargs["request_id"], uid)

    def test_download(self):
        with cli.tempfile.TemporaryDirectory() as folder, patch.object(cli, "HTTPSConnection") as conn:
            out = cli.Path(folder) / "result"
            res = conn.return_value.getresponse.return_value
            res.status, res.length = 200, 0
            res.read.side_effect = [b"first", b"", b"second", b""]
            cli.save("https://example.org/product", out)
            with self.assertRaises(FileExistsError):
                cli.save("https://example.org/product", out)
            self.assertEqual(out.read_bytes(), b"first")
            with self.assertRaises(ValueError):
                cli.save("http://example.org/product", out)
