# ``DepictionKit/DepictionAction``

What a button or link in a depiction does.

## Overview

Depictions write actions as text:

| Text | Action |
| --- | --- |
| `https://example.com` | ``openURL(url:external:)`` |
| `mailto:someone@example.com` | ``openURL(url:external:)``, always outside the app |
| `nd://open-package=com.example.package` | ``openPackage(bundle:)`` |
| `nd://open-depiction=https://example.com/depiction.json` | ``openDepiction(url:)`` |
| `depiction-https://example.com/depiction.json` | ``openDepiction(url:)`` |
| `nd://add-repo=https://repo.example.com` | ``addRepo(url:)`` |
| `form-https://example.com/form.json` | ``openForm(url:)`` |
| `showInstalledContents` | ``showInstalledContents`` |
| `showRepoContext` | ``showRepoContext`` |
| A URL with any other scheme | ``custom(action:)`` |

Anything else becomes ``actionError(error:action:)``.
