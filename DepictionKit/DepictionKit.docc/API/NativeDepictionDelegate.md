# ``DepictionKit/NativeDepictionDelegate``

Handles the actions of a depiction, and customises how it loads images and presents screens.

## Overview

Only ``depictionView(_:handle:)`` is required.

- ``depictionView(_:handle:)`` is called when a button or link is pressed. Return whether you handled the action.
- ``depictionView(_:cachedImageDataFor:)`` lets you provide images from your own cache. Return `nil` to download the image.
- ``depictionView(_:present:)`` is called to show a screen, such as a full screen screenshot. By default, the nearest view controller presents it.
- ``depictionViewDidFinishLayout(_:)`` is called when the depiction becomes visible. That's once its text has loaded, or after two seconds.
