import unittest
import threading
from urllib.request import urlopen
from urllib.error import HTTPError
from http.server import ThreadingHTTPServer
from app.main import Handler

class ApiTest(unittest.TestCase):
    def test_endpoints(self):
        server = ThreadingHTTPServer(('127.0.0.1', 0), Handler)
        thread = threading.Thread(target=server.serve_forever)
        thread.start()
        try:
            base = f'http://127.0.0.1:{server.server_port}'
            for path in ('/', '/health', '/ready'):
                with urlopen(base + path, timeout=3) as response:
                    self.assertEqual(response.status, 200)
                    self.assertEqual(response.read(), b'{"status": "ok"}')
            with self.assertRaises(HTTPError) as error:
                urlopen(base + '/missing', timeout=3)
            self.assertEqual(error.exception.code, 404)
        finally:
            server.shutdown()
            thread.join()
            server.server_close()
