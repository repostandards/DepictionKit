# ``DepictionKit/TextViewProperties``

@Metadata {
    @DisplayName("TextView")
    @DocumentationExtension(mergeBehavior: override)
}

Paragraphs of formatted text, written in Markdown or HTML.

## Example

![A paragraph with bold text and a link.](text-view)

```json
{
  "name": "TextView",
  "properties": {
    "content": "Supports **bold**, [links](https://example.com) and lists."
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `content` | String | Required | The text to show. Markdown can contain HTML too. |
| `format` | ``TextFormatting`` | `markdown` | How the text is written. |
| `tint_override` | ``Color`` | None | Replaces the tint color of the depiction, for this view only. |
