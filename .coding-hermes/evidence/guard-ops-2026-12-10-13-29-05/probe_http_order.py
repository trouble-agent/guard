#!/usr/bin/env python3
"""Discriminating probe: does /check enforce the 8 MiB cap before JSON decode?

README.md:462-476 states the five /check outcomes are "checked in this order"
and lists 413 (body cap) LAST, after both 400 rungs. cmd/guardd/main.go:264-276
reads the body through a LimitReader and checks the size cap BEFORE json.Decode.
A body that is BOTH malformed and over the cap discriminates the two orders:
413 means the cap ran first; a 400 parse error means decode ran first.

Usage: python3 probe_http_order.py <base-url> <token>
"""
import sys
import urllib.error
import urllib.request

BASE = sys.argv[1].rstrip("/")
TOKEN = sys.argv[2]
CAP = 8 * 1024 * 1024


def call(method, path, body=None, token=None, read=200):
    headers = {"Content-Type": "application/json"}
    if token is not None:
        headers["X-Operator-Token"] = token
    req = urllib.request.Request(BASE + path, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req) as r:
            return r.status, r.read(read).decode("utf-8", "replace").strip()
    except urllib.error.HTTPError as e:
        return e.code, e.read(read).decode("utf-8", "replace").strip()
    except Exception as e:  # connection reset while the server refuses early
        return "EXC", "%s: %s" % (type(e).__name__, e)


def arm(label, *args, **kw):
    code, body = call(*args, **kw)
    print("ARM: %s\n  status=%s body=%r" % (label, code, body))
    return code


arm("over-cap AND malformed (%d bytes of 'x')" % (CAP + 1),
    "POST", "/check", body=b"x" * (CAP + 1), token=TOKEN)
arm("under-cap malformed (16 bytes of 'x')", "POST", "/check", body=b"x" * 16, token=TOKEN)
arm("valid JSON, empty content", "POST", "/check", body=b'{"content":""}', token=TOKEN)
arm("GET /check with valid token (wrong method)", "GET", "/check", token=TOKEN)
arm("wrong token, over-cap body", "POST", "/check", body=b"x" * (CAP + 1), token="wrong")
arm("wrong token, small body", "POST", "/check", body=b'{"content":"hi"}', token="wrong")
arm("GET /healthz (no token)", "GET", "/healthz")
arm("GET /health (no token)", "GET", "/health")
