# Agent guidelines for Arclight

These guidelines apply to anyone (human or AI agent) contributing to Arclight.

## Tests

### Choose the right spec type
- Test at the lowest level that exercises the change.
- `spec/features` covers what a page shows and does end to end: a page exists,
  displays its key content, and supports user interactions.
- Edge cases of how a single field is formatted, escaped, or sanitized belong in
  the spec for the unit that does the formatting (helper, presenter, component),
  not in a feature spec.
- View specs are soft-deprecated. Don't add them, and don't add specs for views the
  change didn't touch. Use component specs (`spec/components`) for rendering.

### Extend existing coverage before adding new
- Before writing a spec, search for an existing example covering the same field or
  method. If one exists, turn its `it` into a `describe` and add a `context` for the
  new case (e.g. a new fixture), rather than adding a parallel block elsewhere.
- Don't re-test behavior owned by another unit. If a method delegates to a helper
  (e.g. sanitizing via `render_html_tags`), test that it delegates; put edge cases
  like unsafe HTML in that helper's spec.

### Structure
- One `describe` per method under test: `describe '#normalized_title'`,
  `describe '.from_config'`. Use `context` for variations within a method
  (`context 'with a formatted title'`). Don't nest a bare `context` directly under
  the top-level class `describe`.
  - Exception: for a component, or a class with a single public method (e.g. a
    value object whose only method is `to_s`), contexts may sit directly under the
    top-level `describe`.
- Every assertion should be traceable to a reason. Don't assert on
  attributes or strings that the code under test couldn't have produced.

### Capybara
- Scope assertions with `within '<selector>' do ... end` rather than
  `el = page.find(...)` followed by `expect(el)...`.

## Code
- Escape HTML with `ERB::Util.html_escape` (nil-safe, matches existing code), not
  `CGI.escapeHTML`.
