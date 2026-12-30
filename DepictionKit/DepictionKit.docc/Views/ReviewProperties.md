# ``DepictionKit/ReviewProperties``

@Metadata {
    @DisplayName("Review")
}

A review on a card, with an optional author and rating.

## Example

![A card with a title, an author, a rating of four and a half stars, and text.](review)

```json
{
  "name": "Review",
  "properties": {
    "title": "Works great",
    "author": "Someone",
    "rating": 4.5,
    "body": "I would **recommend** it."
  }
}
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | String | Required | The title of the review. |
| `author` | String | None | Who wrote the review. |
| `body` | String | Required | The text of the review. |
| `format` | ``TextFormatting`` | `markdown` | How the text is written. |
| `rating` | Number | None | The number of stars, from `0` to `5`. |
| `tint_override` | ``Color`` | None | Replaces the tint color of the depiction, for this view only. |
