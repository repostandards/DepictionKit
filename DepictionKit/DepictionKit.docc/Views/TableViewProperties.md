# ``DepictionKit/TableViewProperties``

@Metadata {
    @DisplayName("TableView")
}

A list of rows with separators between them.

## Example

![A row that shows the version, above a row that links to a website.](table-view)

```json
{
  "name": "TableView",
  "properties": {
    "elements": [
      { "name": "TableItem", "properties": { "title": "Version", "text": "1.0" } },
      { "name": "TableButton", "properties": { "text": "Website", "action": "https://example.com" } }
    ]
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `elements` | List of ``TableElement`` | Required | The rows, from top to bottom. |
| `tint_override` | ``Color`` | None | Replaces the tint color of the depiction, for this view only. |
