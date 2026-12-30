# ``DepictionKit/SpacerProperties``

@Metadata {
    @DisplayName("Spacer")
}

Empty space between views.

## Example

![Two headings with empty space between them.](spacer)

```json
[
  { "name": "HeadingView", "properties": { "text": "Above", "level": 3 } },
  { "name": "Spacer", "properties": { "spacing": 20 } },
  { "name": "HeadingView", "properties": { "text": "Below", "level": 3 } }
]
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `spacing` | Number | `10` | The height of the space in points, or its width in a horizontal ``StackViewProperties``. |
