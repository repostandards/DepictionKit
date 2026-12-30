# ``DepictionKit/RatingProperties``

@Metadata {
    @DisplayName("Rating")
}

A rating out of five stars.

## Example

![Four and a half stars.](rating)

```json
{ "name": "Rating", "properties": { "rating": 4.5 } }
```

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `rating` | Number | Required | The number of stars, from `0` to `5`. |
| `alignment` | ``Alignment`` | `left` | Where the view sits when it's narrower than the screen. |
