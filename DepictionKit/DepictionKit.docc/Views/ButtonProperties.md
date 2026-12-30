# ``DepictionKit/ButtonProperties``

@Metadata {
    @DisplayName("Button")
}

Makes the views inside it pressable.

## Example

![A button that says Example Package.](button)

```json
{
  "name": "Button",
  "properties": {
    "action": "nd://open-package=com.example.package",
    "children": [
      { "name": "HeadingView", "properties": { "text": "Example Package", "level": 3 } }
    ]
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `children` | List of ``View`` | Required | The views inside the button, from top to bottom. |
| `action` | String | Required | What happens when it's pressed. See ``DepictionAction``. |
| `external` | Boolean | `false` | Opens web links outside the app. |
| `tint_override` | ``Color`` | None | Replaces the tint color of the depiction, for this view only. |
