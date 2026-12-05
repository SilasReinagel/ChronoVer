# ChronoVer

**Know when. Keep moving.**

Timestamp versioning for software that moves fast.

[Website](https://chronover.silas905295.chatgpt.site) · [Agent reference](https://chronover.silas905295.chatgpt.site/llms.txt)

```text
2026.12.05.00.45.53.123
YYYY.MM.DD.HH.mm.ss.SSS
```

ChronoVer identifies a software release by its UTC timestamp, down to the millisecond. Humans and agents can read its recency directly. Fixed-width strings sort chronologically.

## Why ChronoVer?

In the age of AI, software can evolve at near-light speed. Websites, hosted tools, and MCP servers may change many times a day. For many interactions, humans and agents need to know how recent a release is without decoding a release counter or looking up a changelog.

ChronoVer puts that context in the version itself. Exact versions still matter for reproducibility, debugging, and pinned dependencies. Compatibility belongs in explicit contracts, capability discovery, and release notes; a newer timestamp does not promise a compatible interface.

## Specification

This README is the normative ChronoVer specification, revision 1. The words MUST, MUST NOT, SHOULD, and MAY express requirements, prohibitions, recommendations, and options within this document.

### Format

A version MUST contain seven decimal fields separated by six ASCII periods:

```text
YYYY.MM.DD.HH.mm.ss.SSS
```

| Field | Meaning | Width | Valid values |
| --- | --- | --- | --- |
| `YYYY` | UTC year | 4 | `0001`–`9999` |
| `MM` | UTC month | 2 | `01`–`12` |
| `DD` | UTC day of month | 2 | `01`–`31`, valid for the month and year |
| `HH` | UTC hour, 24-hour clock | 2 | `00`–`23` |
| `mm` | UTC minute | 2 | `00`–`59` |
| `ss` | UTC second | 2 | `00`–`59` |
| `SSS` | Millisecond within the second | 3 | `000`–`999` |

Every field MUST be zero-padded to its specified width. Every version is exactly 23 ASCII characters. Field tokens are descriptive notation, not a universal date-format string.

Versions MUST use UTC and valid Gregorian dates. Local time, offsets, a trailing `Z`, prefixes, suffixes, and extra fields are not part of the canonical version. Leap-second labels (`ss = 60`) are not supported. Sub-millisecond precision MUST be truncated, never rounded.

### Assignment and identity

1. A project MUST choose and document one assignment event: the build time or release time. All versions in that release stream MUST use the same policy. Release time is the default recommendation.
2. A version MUST be assigned once, at the chosen event, using the producer's UTC clock. It MUST remain unchanged when the same release is copied, mirrored, or redeployed.
3. A release stream MUST NOT assign the same version to different releases. If two assignments fall in the same millisecond, the producer MUST wait for a later clock reading or reject the second assignment. Distributed producers MUST coordinate allocation within that stream.
4. Newly assigned versions in one stream MUST be greater than the last assigned version. If a clock moves backward or repeats, the producer MUST wait until the clock advances past the previous assignment, or fail. It MUST NOT invent a future timestamp to conceal clock drift.
5. A timestamp is not a globally unique identifier, a content hash, or proof that a clock was accurate. Keep artifact digests and source commit IDs separately when integrity or reproducibility matters.

Rolling back means deploying an existing release with its original version. The active version can therefore decrease even though newly assigned versions increase. Rebuilding produces a new release with a new version.

### Comparison

Validate both operands before comparing. Compare canonical versions as ASCII strings, or compare their seven fields numerically from left to right. Both produce the same timestamp ordering.

```text
2026.12.05.00.45.53.009 < 2026.12.05.00.45.53.123
2026.12.31.23.59.59.999 < 2027.01.01.00.00.00.000
```

ChronoVer expresses recorded time, not causality across independent clocks. Do not infer compatibility, quality, security, or support status from the timestamp alone.

### Validation

This regular expression checks field shape and basic ranges. A validator MUST additionally reject impossible Gregorian dates and year `0000`.

```regex
^[0-9]{4}\.(0[1-9]|1[0-2])\.(0[1-9]|[12][0-9]|3[01])\.([01][0-9]|2[0-3])\.[0-5][0-9]\.[0-5][0-9]\.[0-9]{3}$
```

A full-match API MUST be used, or the implementation MUST also check length and reject trailing newlines.

Valid: `2024.02.29.00.00.00.000`. Invalid: `2026.02.29.00.00.00.000`, `2026.2.05.00.00.00.000`, `2026.12.05.00.00.60.000`.

### Generate a timestamp

JavaScript, for years 0001–9999:

```js
const version = new Date().toISOString()
  .replace(/[-:T]/g, '.')
  .replace(/Z$/, '');
```

Python:

```python
from datetime import datetime, timezone

now = datetime.now(timezone.utc)
version = (
    f"{now.year:04d}.{now.month:02d}.{now.day:02d}."
    f"{now.hour:02d}.{now.minute:02d}.{now.second:02d}."
    f"{now.microsecond // 1000:03d}"
)
```

These examples format the clock. Release tooling must additionally enforce the assignment, collision, and clock rollback rules above. `scripts/chronover.mjs` supplies a dependency-free formatter, validator, and single-process allocator.

## When to use it

Use ChronoVer for websites, deployed applications, MCP server implementations, internal tools, build artifacts, and continuously delivered services where release recency is useful context.

An MCP implementation may expose ChronoVer as its implementation version while continuing to use the protocol's prescribed protocol version. ChronoVer does not replace protocol negotiation.

ChronoVer is a timestamp-based member of the broader [Calendar Versioning](https://calver.org/) family. Its canonical seven-field form is not Semantic Versioning. Package ecosystems that enforce SemVer need their required package version separately; ChronoVer can be stored as release metadata.

## Questions

**What does a ChronoVer version tell an agent?**  
The UTC build or release time under the project's documented policy. Agents can calculate age and compare recorded timestamps. They should inspect capabilities and compatibility contracts separately.

**Does millisecond precision guarantee unique versions?**  
No. Producers must coordinate within each release stream and handle collisions. Precision is not uniqueness or clock accuracy.

**Why include milliseconds?**  
Automated workflows can produce multiple releases per second. Three fractional digits provide finer resolution while keeping a fixed, readable format.

**Does ChronoVer replace SemVer everywhere?**  
No. It is useful when recency is the primary version signal. Keep semantic compatibility versions where consumers and tooling depend on them.

## Website and development

The website is a single `dist/index.html` with inline CSS and JavaScript. It has no runtime dependencies, external fonts, analytics, or build step. Static supporting files provide icons, Open Graph artwork, search metadata, and agent documentation.

```sh
node --test
python3 -m http.server 4173 --directory dist
```

Open `http://localhost:4173`. The live timestamp example uses the visitor's clock; it is illustrative, not the website's release version.

- `dist/llms.txt`: compact agent reference.
- `dist/llms-full.txt`: complete specification.
- `dist/og.png`: 1200 × 630 social preview.
- `dist/robots.txt` and `dist/sitemap.xml`: crawler discovery.
- `.openai/hosting.json`: Sites deployment configuration.

When editing this specification, synchronize `dist/llms-full.txt` and relevant website text. When moving the site, update the canonical origin in HTML, JSON-LD, the sitemap, robots file, and agent references.

## License

MIT. The specification, website, and example code are open for reuse.
