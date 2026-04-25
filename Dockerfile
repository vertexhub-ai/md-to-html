# syntax=docker/dockerfile:1.6

# ---------- builder ----------
FROM rust:1.88-slim AS builder
WORKDIR /build

RUN apt-get update \
    && apt-get install -y --no-install-recommends pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Prime the dependency cache so source-only changes don't refetch crates.
COPY Cargo.toml ./
RUN mkdir src \
    && echo 'fn main() {}' > src/main.rs \
    && cargo generate-lockfile \
    && cargo build --release \
    && rm -rf src target/release/md-to-html target/release/deps/md_to_html*

COPY src ./src
RUN cargo build --release \
    && strip target/release/md-to-html

# ---------- runtime ----------
FROM debian:bookworm-slim AS runtime

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --no-create-home --shell /usr/sbin/nologin app

WORKDIR /app
COPY --from=builder /build/target/release/md-to-html /usr/local/bin/md-to-html

ENV LISTEN_ADDR=0.0.0.0:8080
EXPOSE 8080
USER app:app

ENTRYPOINT ["/usr/local/bin/md-to-html"]
