<!-- Generated with Gemini Neon 4 -->
# swapfile

A module that generates a first-boot initializer and systemd `.swap` unit for a persistent swapfile (supports both `ext4` and `btrfs`, with SELinux `swapfile_t` labeling).

## Example

```yaml
  - type: swapfile
    source: local
    size: 8G
    path: /var/swap/swapfile
```
