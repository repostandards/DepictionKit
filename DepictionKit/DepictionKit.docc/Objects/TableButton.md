# ``DepictionKit/TableButton``

A row that can be pressed.

## Example

![A row with an icon, the text Website and an arrow on the right.](table-button)

```json
{
  "name": "TableButton",
  "properties": {
    "text": "Website",
    "icon": "https://example.com/icon.png",
    "action": "https://example.com"
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | String | Required | The text of the row. |
| `icon` | URL | None | The address of an icon, shown at 30 by 30 points. |
| `action` | String | Required | What happens when it's pressed. See ``DepictionAction``. |
| `external` | Boolean | `false` | Opens web links outside the app. |
| `tint_override` | ``Color`` | None | Replaces the tint color of the depiction, for this view only. |
