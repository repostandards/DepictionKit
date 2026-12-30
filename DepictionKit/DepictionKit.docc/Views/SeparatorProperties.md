# ``DepictionKit/SeparatorProperties``

@Metadata {
    @DisplayName("Separator")
}

A thin line between views.

## Example

![A thin line between two headings.](separator)

```json
[
  { "name": "HeadingView", "properties": { "text": "Above", "level": 3 } },
  { "name": "Separator", "properties": {} },
  { "name": "HeadingView", "properties": { "text": "Below", "level": 3 } }
]
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `direction` | ``Orientation`` | `horizontal` | The direction of the line. Use `vertical` between the views of a horizontal ``StackViewProperties``. |
