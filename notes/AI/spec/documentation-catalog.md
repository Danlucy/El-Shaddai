---
status: current
summary: Where to keep project development documents and how to list them for readers.
read_when: creating, moving, reclassifying or retiring project documentation
---

# Maintaining the documentation catalogs

| If the document contains… | Put it in… |
| --- | --- |
| A contract, convention, architecture reference, setup guide, project goal, implementation specification, reviewable plan, or acceptance criteria | The owning project's [`notes/AI/spec/`](README.md) |
| Research, comparisons, brainstorms, or a proposal whose options are still open | The owning project's [`notes/AI/idea/`](../idea/README.md) |
| A scratch plan, investigation in progress, work log, handoff, or other note that can expire with a job | The owning project's `notes/AI/temp/` or the shared root [`notes/AI/temp/`](../temp/README.md) for cross-component work |
| Human-authored notes | The owning project's [`notes/HUMAN/`](../../HUMAN/README.md) |

## Repository note locations

- **Root `notes/AI/` (`notes/AI/{spec,idea,temp}/`):** Repository-wide contracts, cross-component plans spanning `apps/*`, `packages/*`, `functions/`, and `firestore.rules`, shared backend/security specifications, and workspace setup guides.
- **Mobile app `apps/mobile/notes/AI/`:** Specifications, research, and temporary work notes scoped to the `mobile` Flutter app (`apps/mobile/`).
- **Web app `apps/web/notes/AI/`:** Specifications, research, and temporary work notes scoped to the `website` Flutter web app (`apps/web/`).
- **Operational & legacy files:** Keep operational entry points such as `README.md`, `AGENTS.md`, skills under `.agents/`, and existing continuity documents (`apps/AIDOC.md`, `apps/PLAN-*.md`) in their existing locations unless explicitly asked to migrate them. Honor any specific destination requested by the user.

## Frontmatter and catalog entries

Start every Markdown file under these project `notes/AI/spec/`, `notes/AI/idea/`, and `notes/AI/temp/` directories, including their catalog READMEs, with these five YAML lines. Keep each value on one line. Quote text containing YAML punctuation such as a colon followed by a space.

```yaml
---
status: current
summary: API contract for the booking submission callable.
read_when: changing submitBooking payloads, validation or callers
---
```

Use the status that describes how someone can rely on the document today.

| Status | Meaning |
| --- | --- |
| `current` | Maintained guidance for the present project. |
| `draft` | Proposed work or exploratory material open for review. |
| `in-progress` | Work is underway and decisions or results are still developing. |
| `historical` | A point-in-time record useful for its original context. |
| `superseded` | A newer decision or document replaces it. Link to the successor. |

An idea can inform a decision. Record the adopted contract in a spec and link the two. A plan's status describes the document's lifecycle. Implementation approval comes from the user.

In the same edit, add or update the entry in the containing folder's `README.md`. Give each document a relative link, its frontmatter status, and a concrete reason to open it. For example, a spec catalog can list:

```markdown
- [Booking Callable API](booking-callable-api.md) — `[current]` Read before changing submitBooking endpoints, request payloads, or callers.
```

Use the component catalogs for local entries. Link to those catalogs from the [root spec catalog](README.md) and [root idea catalog](../idea/README.md). A catalog does not list itself. Keep cross-cutting read triggers in `AGENTS.md` short and link to the owning spec.

## Naming and retirement

Name new documents `YYYY-MM-DD-short-topic.md` in lowercase kebab-case. Preserve established filenames and update the existing document when the topic already has a home. Update catalog entries and incoming links when moving, replacing, or removing a document.

When closing a `notes/AI/temp/` item, move useful decisions or research into the owning `notes/AI/spec/` or `notes/AI/idea/`, then retire the temporary note and its entry. Keep private source files, generated user documents, credentials, and runtime artifacts out of all `notes/` folders.
