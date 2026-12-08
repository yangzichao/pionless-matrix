# Layout after cuts

For each container whose text shrank, apply the matching row. Keep every gesture, menu, selection, and accessibility label the old container had.

| What the cut left | Change it to |
|---|---|
| A card or tile holding one word, or an icon and one word | A plain list row: icon plus title, selection shown by tinting the row, no card border |
| A grid of such cards | A vertical list |
| A row of label, caption, and switch, now label and switch | One line: label, an optional "?" right after it, the switch at the trailing edge |
| A section header over a single item | Merge the item into the neighboring section, or drop the header |
| A column much wider than its content | Narrow it to the longest label and align its top with the content beside it |
| A header block that lost its subtitle | Cut the padding left for the subtitle so the title sits close to what it names |
| A page whose header was deleted | Start the content at the top margin, aligned with the columns beside it |
| A secondary action that sat beside a caption, such as "Restore hidden items" | A small borderless menu or link at the end of the list |
| Empty space where explanatory text was | Close the gap; do not fill it with new text |

Then check the whole screen:

- Use one row pattern per kind of control: every toggle row looks the same.
- Line up the left edges of titles, and the tops of side-by-side columns.
- Render the language with the longest strings and the narrowest window the product allows.
- No box on the screen should look empty.
