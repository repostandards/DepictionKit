# ``DepictionKit/StackViewProperties``

@Metadata {
    @DisplayName("StackView")
}

Lays out views in a column or a row.

## Example

![An icon with a heading to the right of it.](stack-view)

```json
{
  "name": "StackView",
  "properties": {
    "orientation": "horizontal",
    "children": [
      {
        "name": "ImageView",
        "properties": {
          "url": "https://example.com/icon.png",
          "alt_text": "",
          "image_size": { "width": 60, "height": 60 }
        }
      },
      { "name": "HeadingView", "properties": { "text": "Example Package", "level": 3 } }
    ]
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `children` | List of ``View`` | Required | The views to lay out, in order. |
| `orientation` | ``Orientation`` | `vertical` | Whether the views form a column or a row. |
| `columns_on_pad` | Boolean | `false` | Shows the views of a vertical stack side by side, in columns of equal width, on iPads with enough room. |
| `scrolling_item_width` | Number | None | Makes a horizontal stack scroll sideways, with each view this many points wide. |

## Scrolling rows

Set `scrolling_item_width` to show more views than fit on the screen:

![A banner, with a second banner to the right that continues past the edge of the screen.](stack-view-scrolling)

```json
{
  "name": "StackView",
  "properties": {
    "orientation": "horizontal",
    "scrolling_item_width": 272,
    "children": [
      {
        "name": "ImageView",
        "properties": {
          "url": "https://example.com/banner-1.png",
          "alt_text": "The first banner",
          "image_size": { "width": 272, "height": 153 },
          "corner_radius": 10
        }
      },
      {
        "name": "ImageView",
        "properties": {
          "url": "https://example.com/banner-2.png",
          "alt_text": "The second banner",
          "image_size": { "width": 272, "height": 153 },
          "corner_radius": 10
        }
      }
    ]
  }
}
```

## Columns on iPad

Set `columns_on_pad` to use the width of an iPad. On an iPhone, the views stay below each other:

![Two headings on an iPad, side by side, each with a paragraph below it.](stack-view-columns)

```json
{
  "name": "StackView",
  "properties": {
    "columns_on_pad": true,
    "children": [
      {
        "name": "StackView",
        "properties": {
          "children": [
            { "name": "HeadingView", "properties": { "text": "Features", "level": 2 } },
            { "name": "TextView", "properties": { "content": "Themes, gestures and widgets." } }
          ]
        }
      },
      {
        "name": "StackView",
        "properties": {
          "children": [
            { "name": "HeadingView", "properties": { "text": "What's New", "level": 2 } },
            { "name": "TextView", "properties": { "content": "Faster, with fewer bugs." } }
          ]
        }
      }
    ]
  }
}
```
