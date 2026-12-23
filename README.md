# helix-lsm

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Rust](https://img.shields.io/badge/Rust-2024%20Edition-orange.svg)](https://www.rust-lang.org/)

Lightweight embedded Log-Structured Merge-tree (LSM) key-value storage engine in pure Rust with zero runtime dependencies.

## Architecture

```text
Writes (put / delete)
       │
       ├──► Write-Ahead Log (wal.rs) ──► buffered append + checksum
       │
       └──► MemTable (memtable.rs) ──► BTreeMap with byte threshold
                  │
            (byte_size >= threshold)
                  ▼
       Immutable SSTables (sstable.rs)
       ┌──────────────────────────────────────────────┐
       │  Data Block  |  Sparse Index  | Bloom Filter │
       └──────────────────────────────────────────────┘
                  │
            (sstable count >= threshold, or compact())
                  ▼
       Compactor (compactor.rs) ──► synchronous merge & tombstone pruning
```

### Core Modules
- `wal.rs` — Append-only write-ahead log (`WalWriter`, `WalReader`, `RecordType`) with 32-bit FNV-1a record checksums. `append()` flushes the `BufWriter`; call `WalWriter::sync()` for explicit `sync_all()`.
- `memtable.rs` — In-memory `BTreeMap` write buffer (`MemTable`) tracking approximate key/value byte size.
- `sstable.rs` — Immutable sorted string table writer and reader (`SsTableWriter`, `SsTableReader`) with sparse index (every 8th key), Bloom filter, and 20-byte footer.
- `bloom.rs` — Bit-array Bloom filter (`BloomFilter`) using FNV-1a double hashing.
- `compactor.rs` — Synchronous SSTable merger (`Compactor::compact`) that deduplicates keys and drops tombstones.

Additional standalone building-block modules exported from the crate include `block_cache`, `block_index`, `column_family`, `comparator`, `counting_bloom`, `crc`, `data_block`, `leveled_compaction`, `manifest`, `merge_iter`, `mmap_reader`, `prefix_block`, `range_scan`, `skiplist_memtable`, `snapshot`, `sstable_meta`, `stats`, `table_builder`, `tombstone_gc`, `varint`, `wal_aligned`, `write_batch`, and `write_throttle`.

## Quick Start

```bash
# Run unit and integration tests
cargo test

# Build release artifacts
cargo build --release
```

### Usage

```rust
use helix_lsm::{LsmConfig, LsmEngine};

fn main() -> std::io::Result<()> {
    let mut engine = LsmEngine::open("./data", LsmConfig::default())?;

    // Write
    engine.put(b"user:1001", b"{\"name\":\"Alice\"}")?;

    // Read (MemTable -> SSTables newest to oldest)
    if let Some(val) = engine.get(b"user:1001")? {
        println!("Value: {}", String::from_utf8_lossy(&val));
    }

    // Delete (writes a tombstone)
    engine.delete(b"user:1001")?;

    // Optional explicit flush / compaction
    engine.flush()?;
    engine.compact()?;

    Ok(())
}
```

## License

Apache License 2.0 © [n1khy](https://github.com/n1khy). See [LICENSE](LICENSE) and [NOTICE](NOTICE).
