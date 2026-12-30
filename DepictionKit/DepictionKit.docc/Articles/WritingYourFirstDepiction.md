# Writing Your First Depiction

Describe a package with JSON that's easy to write by hand and to generate.

## Start with the base

Every depiction has the same base:

```json
{
  "$schema": "./schema.json",
  "tint_color": "#5856d6",
  "children": []
}
```

- `$schema` lets your editor check the depiction. DepictionKit ignores it.
- `tint_color` is a ``Color`` used for links, buttons and ratings. Without it, the app's own tint color is used.
- `children` is the list of views in the depiction, from top to bottom. It's required.

## Add views

Every view has a name and properties, and both are required:

```json
{
  "name": "HeadingView",
  "properties": {
    "text": "Example Header",
    "alignment": "center"
  }
}
```

- `name` is the type of view. See ``DepictionKit`` for the full list.
- `properties` are the settings of the view. Each view's page lists the ones it has.

> Important: If a view has an unknown name or is missing a required property, the whole depiction can't be shown.

## Put it together

This depiction has a banner, a description and a button that opens another package:

![A banner, a paragraph and a row that says More like this.](first-depiction)

```json
{
  "$schema": "./schema.json",
  "tint_color": {
    "light_theme": "#5856d6",
    "dark_theme": "#7d7aff"
  },
  "children": [
    {
      "name": "ImageView",
      "properties": {
        "url": "https://example.com/banner.png",
        "alt_text": "The settings of the tweak",
        "image_size": { "width": 640, "height": 360 },
        "corner_radius": 10
      }
    },
    {
      "name": "TextView",
      "properties": {
        "content": "Makes your home screen **much** better."
      }
    },
    {
      "name": "TableView",
      "properties": {
        "elements": [
          {
            "name": "TableButton",
            "properties": {
              "text": "More like this",
              "action": "nd://open-package=com.example.package"
            }
          }
        ]
      }
    }
  ]
}
```

## Add the depiction to your package

Set the `Native-Depiction` key in your package's control file to the URL of the depiction. To set a header image, use the `Header` key.
