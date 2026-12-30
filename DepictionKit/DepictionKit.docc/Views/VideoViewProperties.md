# ``DepictionKit/VideoViewProperties``

@Metadata {
    @DisplayName("VideoView")
    @DocumentationExtension(mergeBehavior: override)
}

A video, played by iOS or in an embedded web page.

## Example

![The first frame of a video, with rounded corners.](video-view)

```json
{
  "name": "VideoView",
  "properties": {
    "url": "https://example.com/demo.mp4",
    "alt_text": "A demo of the tweak",
    "player_size": { "width": 640, "height": 360 },
    "corner_radius": 10
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `url` | URL | Required | The address of the video, or of the page to embed when `player` is `web`. |
| `alt_text` | String | Required | A description of the video, read aloud by VoiceOver. |
| `player` | ``Player`` | `native` | What plays the video. |
| `player_size` | ``MediaSize`` | Required | The size of the player. Players wider than the screen shrink to fit. |
| `autoplay` | ``VideoAutoplay`` | `disabled` | Whether the video starts by itself. Videos that do are muted. |
| `corner_radius` | Number | `4` | How round the corners are, in points. |
| `show_controls` | Boolean | `false` | Makes the playback controls available. They always are when `autoplay` is `disabled`. |
| `alignment` | ``Alignment`` | `left` | Where the view sits when it's narrower than the screen. |

> Note: `autoplay` and `show_controls` only apply to the `native` player.
