# Verdicts

## 1. Delete, restates

Cover the string. If the user loses nothing because the title, label, control, or nearby UI already says it, delete it.

| Shown with | String | Why it goes |
|---|---|---|
| Field label "Password" | "Enter your password" | Restates the label |
| Action named "Translate" | "Translates the selected text" | Restates the name |
| Section "Shortcuts" | "Set your keyboard shortcuts" | Restates the header |
| Selected sidebar item "AI Actions" | Page header "Manage AI actions" | Restates the navigation |
| A hint already shown above | The same hint again, lower on the screen | Says it twice |

## 2. Delete, filler

The string tells the user nothing they can act on. Tells:

- **Category or origin with no consequence:** "Built-in", "Custom", or "Default" under every row. If the difference matters (a built-in item cannot be deleted), flag it for the owner instead of keeping the caption.
- **A count or a slot name:** "Four essentials", "3 actions", "Overview", "Options", "Welcome".
- **Pep or generic advice:** "Add others to fit your work.", "Useful starting points", "Get the most out of it".
- **A disclaimer the context already makes:** "Illustrative example" on something that is plainly a sample. Keep it if a user could mistake the sample for real data.
- **An evaluative adjective with no fact:** "Powerful", "Seamless", "Smart", "Simple", "Easy". Replace it with the fact or cut it. Product terms ("Advanced settings") are not filler.
- **Three parallel vague words:** "Fast. Simple. Secure."
- **Template leftovers:** "Your text here", "Description" where content belongs, "TODO", lorem ipsum, `{name}` unfilled.

## 3. Keep visible

- the consequence of a destructive or irreversible action;
- what data leaves the device or goes to a third party: say it in the label ("Send window title to AI") or in a one-line caption;
- payment or access terms that gate the choice;
- current state the user must see ("Not signed in", "3 of 50 used");
- a required format or constraint, before submission ("8+ characters");
- an error: what failed and the way out;
- an empty state: why it is empty and the next step.

## 4. Fold into title

"Send window title" instead of "Context" plus a caption explaining it. Check the new title's length in every shipped language.

## 5. Move behind "?"

True and specific, needed once or rarely, and the screen works without it:

- how a setting works, once its label says what it does ("Takes effect the next time you record");
- the terms and limits of an offer that do not gate the choice;
- what an option does in detail ("Auto Apply runs this action without asking");
- a format note longer than one line.
