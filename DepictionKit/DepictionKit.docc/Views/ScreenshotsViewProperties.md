# ``DepictionKit/ScreenshotsViewProperties``

@Metadata {
    @DisplayName("ScreenshotsView")
}

A row of screenshots that scrolls sideways. Pressing one shows it full screen.

## Example

![Three screenshots of an iPhone next to each other.](screenshots-view)

```json
{
  "name": "ScreenshotsView",
  "properties": {
    "corner_radius": 12,
    "screenshots": [
      { "url": "https://example.com/1.png", "alt_text": "The lock screen" },
      { "url": "https://example.com/2.png", "alt_text": "The home screen" },
      { "url": "https://example.com/3.png", "alt_text": "The settings" }
    ]
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `screenshots` | List of ``Screenshot`` | Required | The screenshots, in order. |
| `corner_radius` | Number | `4` | How round the corners are, in points. |
