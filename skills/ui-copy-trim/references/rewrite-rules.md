# Rewrite rules

## Titles

- Name the thing or the outcome. After deleting a subtitle, check whether the title should absorb its point.
- Use one term for one concept across the product. Do not vary words for style.

## Buttons and actions

- Use a verb and an object unless context makes the object obvious: "Delete account", not "OK" or "Submit". "Cancel" and "Close" are fine.
- Name what happens right after the tap. A button that opens a form is named for the form, not for the benefit that comes later.
- Confirmation: name the action in the message and on the button: "Delete 3 photos? This can't be undone." with [Delete 3 photos] [Cancel]. Never "Are you sure?".
- If undo would serve better than a confirmation, flag it for the owner; do not change the behavior.

## Errors

- Say what failed, why when known and useful, and how to recover.
- No error code as the main message, no blame ("You entered…"), no "Oops", no exclamation mark.
- Do not promise a cause or a fix the system cannot know.

## States

Each under 12 words.

| State | Says |
|---|---|
| Loading | What is loading: "Loading your October invoices" |
| Empty | Why it is empty and the next step: "No orders yet. Add a drink to start one." |
| Success | What happened; what is next only if it changes what to do |
| Error | See Errors |

## Help popover text

- One to three sentences that answer the question the removed text answered. Start with the fact, not "This setting…".
- Put the "?" right after the title or label it explains, one per title or group, not one per row. If most rows on a screen need one, rewrite the titles instead.
- Give the "?" control an accessible name.

## Placeholders and helper text

- A placeholder is an example value, never the only label.
- Helper text gives a format, a constraint, or where to find something, in one line.

## Localization

- Write complete sentences; never build a message from concatenated fragments.
- Keep variables where translators can reorder them.
- Leave room for longer translations instead of abbreviating.
