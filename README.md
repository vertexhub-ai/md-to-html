# md-to-html

Tiny Rust microservice that renders Markdown to HTML.

## HTTP API

| Method | Path       | Request body              | Response                |
|--------|------------|---------------------------|-------------------------|
| POST   | `/render`  | `{"markdown":"..."}`      | `{"html":"..."}`        |
| GET    | `/healthz` | —                         | `200 ok`                |

The server binds `0.0.0.0:8080` by default. Set `LISTEN_ADDR` to override
(e.g. `LISTEN_ADDR=127.0.0.1:9000`).

## Run with Docker

```sh
docker build -t md-to-html .
docker run --rm -p 8080:8080 md-to-html
```

## Example

```sh
curl -sS -X POST http://localhost:8080/render \
  -H 'content-type: application/json' \
  -d '{"markdown":"# Hello\n\nThis is **bold** and a [link](https://example.com)."}'
```

Response:

```json
{"html":"<h1>Hello</h1>\n<p>This is <strong>bold</strong> and a <a href=\"https://example.com\">link</a>.</p>\n"}
```

Health check:

```sh
curl -sS http://localhost:8080/healthz
# ok
```

## Stack

- [axum](https://crates.io/crates/axum) 0.7 — HTTP server
- [pulldown-cmark](https://crates.io/crates/pulldown-cmark) — CommonMark parser
  (extensions enabled: tables, footnotes, strikethrough, task lists, smart punctuation)
- Multi-stage Docker build: `rust:1.88-slim` → `debian:bookworm-slim`

## Production

Deployed at <https://md-to-html.vertexhub.ai> (managed by Ops).
