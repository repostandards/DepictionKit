# ``DepictionKit/TabViewProperties``

@Metadata {
    @DisplayName("TabView")
}

Splits the content into tabs.

## Example

![Two tabs named Details and Changelog, with the content of the first one below.](tab-view)

```json
{
  "name": "TabView",
  "properties": {
    "tabs": [
      {
        "title": "Details",
        "children": [
          { "name": "TextView", "properties": { "content": "What it does." } }
        ]
      },
      {
        "title": "Changelog",
        "children": [
          { "name": "TextView", "properties": { "content": "What changed." } }
        ]
      }
    ]
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `tabs` | List of ``Tab`` | Required | The tabs, in order. The first one is selected. |
