# ``DepictionKit/MediaSize``

The size of an image or a video, in points.

## Example

```json
{ "width": 640, "height": 360 }
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `width` | Number | Required | The width in points. |
| `height` | Number | Required | The height in points. |

If an image's width or height is `0`, it keeps the proportions of the image file. A video's proportions are then 16:9.
