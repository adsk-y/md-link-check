# md-link-check

A tiny Ruby tool that finds broken **relative links** in Markdown files. It skips
external URLs, `mailto:`/`tel:`/`data:` links, anchor-only links and anything inside
fenced code blocks. No gems required — only the Ruby standard library.

## Usage

```sh
ruby bin/md_link_check README.md docs/*.md
# README.md:42: missing docs/old-page.md
# checked 2 file(s), 1 broken link(s)

ruby bin/md_link_check README.md --strict   # exit 1 if anything is broken
```

`--strict` is meant for CI: without it the exit code is `0` even when links are
broken. A missing file argument prints usage and exits `2`.

Paths are resolved relative to the Markdown file that contains the link, so the
same command works from any directory.

## Tests

```sh
ruby -Ilib -Itest test/test_md_link_check.rb
```

## License

MIT — see [LICENSE](LICENSE).
