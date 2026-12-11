"""List hyperlinks and their text from one HTML page."""

import argparse
from email.message import Message
from html.parser import HTMLParser
from http.client import HTTPException
import json
from urllib.error import URLError
from urllib.parse import urljoin, urlsplit
from urllib.request import HTTPRedirectHandler, build_opener

MAX_BYTES = 2 * 1024 * 1024
WINDOWS_1252_LABELS = {
    "ansi_x3.4-1968", "ascii", "cp1252", "cp819", "csisolatin1", "ibm819",
    "iso-8859-1", "iso-ir-100", "iso8859-1", "iso88591", "iso_8859-1",
    "iso_8859-1:1987", "l1", "latin1", "us-ascii", "windows-1252", "x-cp1252",
}


def normalize_html_charset(label):
    label = label.strip().lower()
    return "windows-1252" if label in WINDOWS_1252_LABELS else label


def is_web_url(url):
    parts = urlsplit(url)
    return parts.scheme in {"http", "https"} and bool(parts.hostname)


class HttpRedirects(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if not is_web_url(newurl):
            raise URLError("redirect must use HTTP or HTTPS")
        return super().redirect_request(req, fp, code, msg, headers, newurl)


class MetaCharsetParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.charset = None

    def handle_starttag(self, tag, attrs):
        if tag != "meta" or self.charset is not None:
            return
        attrs = dict(attrs)
        charset = attrs.get("charset")
        if not charset and (attrs.get("http-equiv") or "").lower() == "content-type":
            headers = Message()
            headers["Content-Type"] = attrs.get("content") or ""
            charset = headers.get_content_charset()
        if charset:
            charset = normalize_html_charset(charset)
            try:
                b"x".decode(charset, errors="replace")
            except LookupError:
                return
            self.charset = charset


class LinkParser(HTMLParser):
    def __init__(self, base_url):
        super().__init__()
        self.base_url = base_url
        self.links = []
        self.href = None
        self.parts = []

    def handle_starttag(self, tag, attrs):
        if tag == "a":
            self.handle_endtag("a")
            self.href = dict(attrs).get("href")

    def handle_data(self, data):
        if self.href is not None:
            self.parts.append(data)

    def handle_endtag(self, tag):
        if tag != "a" or self.href is None:
            return
        try:
            url = urljoin(self.base_url, self.href)
            if is_web_url(url):
                self.links.append({"url": url, "text": " ".join("".join(self.parts).split())})
        except ValueError:
            pass
        self.href = None
        self.parts.clear()


def parse_links(html, base_url):
    parser = LinkParser(base_url)
    parser.feed(html)
    parser.close()
    parser.handle_endtag("a")
    return parser.links


def download(url):
    if not is_web_url(url):
        raise ValueError("URL must use HTTP or HTTPS")
    with build_opener(HttpRedirects()).open(url, timeout=10) as response:
        if response.headers.get_content_type() not in {"text/html", "application/xhtml+xml"}:
            raise ValueError("response is not HTML")
        content = response.read(MAX_BYTES + 1)
        if len(content) > MAX_BYTES:
            raise ValueError("HTML exceeds the 2 MiB limit")
        charset = response.headers.get_content_charset()
        if charset is None:
            parser = MetaCharsetParser()
            parser.feed(content[:1024].decode("latin-1"))
            charset = parser.charset
        else:
            charset = normalize_html_charset(charset)
        html = content.decode(charset or "utf-8", errors="replace")
        return parse_links(html, response.geturl())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("url")
    args = parser.parse_args()
    try:
        for link in download(args.url):
            print(json.dumps(link))
    except (OSError, ValueError, LookupError, HTTPException) as error:
        parser.exit(1, f"links: {error}\n")


if __name__ == "__main__":
    main()
