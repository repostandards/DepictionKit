# ``DepictionKit/ImageViewProperties``

@Metadata {
    @DisplayName("ImageView")
    @DocumentationExtension(mergeBehavior: override)
}

A single image.

## Example

![A wide banner with rounded corners.](image-view)

```json
{
  "name": "ImageView",
  "properties": {
    "url": "https://example.com/banner.png",
    "alt_text": "The settings of the tweak",
    "image_size": { "width": 640, "height": 360 },
    "corner_radius": 10
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `url` | URL | Required | The address of the image. |
| `alt_text` | String | Required | A description of the image, read aloud by VoiceOver. Leave it empty for decorative images. |
| `image_size` | ``MediaSize`` | Required | The size to show the image at. Images wider than the screen shrink to fit. |
| `corner_radius` | Number | `4` | How round the corners are, in points. |
| `alignment` | ``Alignment`` | `left` | Where the view sits when it's narrower than the screen. |
