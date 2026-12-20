FROM rust:1.82-slim
RUN useradd -m -u 10001 appuser
WORKDIR /app
COPY --chown=appuser:appuser . .
USER appuser
RUN cargo test --no-run
CMD ["cargo", "test"]
