# ``DepictionKit/HeadingViewProperties``

@Metadata {
    @DisplayName("HeadingView")
    @DocumentationExtension(mergeBehavior: override)
}

A heading in one of three sizes.

## Example

![A large heading that says What's New.](heading-view)

```json
{
  "name": "HeadingView",
  "properties": {
    "text": "What's New",
    "level": 2
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | String | Required | The text of the heading. |
| `level` | Integer | `1` | The size, from `1` (the largest) to `3`. |
| `auto_wrap` | Boolean | `true` | Wraps long text onto more lines. When `false`, the text shrinks to fit on one line. |
| `text_color` | ``Color`` | The app's text color | The color of the text. |
| `font_weight` | ``FontWeight`` | `semibold` | How bold the text is. |
| `alignment` | ``Alignment`` | `left` | The alignment of the text. |
