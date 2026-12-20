FROM rust:1.82-slim
WORKDIR /app
COPY . .
RUN cargo test --no-run
CMD ["cargo", "test"]
